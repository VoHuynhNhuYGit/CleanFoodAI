import 'dart:convert';
import 'dart:typed_data';
import 'package:cleanfood_database/cleanfood_database.dart';
import 'package:sqflite/sqflite.dart';
import '../domain/models.dart';
import 'platform_db.dart' if (dart.library.js_interop) 'web_db.dart';

int get now => DateTime.now().millisecondsSinceEpoch;
Json decode(Object? s) => jsonDecode(s as String) as Json;

Future<Database> openJournal({DatabaseFactory? factory, String? path}) async {
  return (factory ?? platformFactory).openDatabase(
    path ?? await platformPath(),
    options: OpenDatabaseOptions(
      version: schemaVersion,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys=ON'),
      onCreate: (db, version) => migrateJournal(db, 0, version),
      onUpgrade: migrateJournal,
    ),
  );
}

// Keep retired rows for old meal references and favorites, hide them in the library.
Future<void> applyCatalog(Database db, Json catalog) => db.transaction((
  t,
) async {
  final revision = catalog['revision'] as int;
  final old = await t.query('metadata', where: 'key=?', whereArgs: ['catalog']);
  if (old.isNotEmpty && int.parse(old.first['value'] as String) >= revision) {
    return;
  }
  for (final entry in Map<String, dynamic>.from(catalog['changes']).entries) {
    final key = 'hidden:${entry.key}';
    if (entry.value == null) {
      await t.insert('metadata', {
        'key': key,
        'value': '1',
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } else {
      final food = Food.from(Json.from(entry.value));
      if (food.id != entry.key || food.category == 'Tự nhập') {
        throw const Problem('Danh mục không hợp lệ.');
      }
      await putFood(t, food, null);
      await t.delete('metadata', where: 'key=?', whereArgs: [key]);
    }
  }
  await t.insert('metadata', {
    'key': 'catalog',
    'value': '$revision',
  }, conflictAlgorithm: ConflictAlgorithm.replace);
});

Future<void> putFood(DatabaseExecutor t, Food f, String? owner) async {
  final existing = await t.query('foods', where: 'id=?', whereArgs: [f.id]);
  if (existing.isNotEmpty && existing.first['owner_profile_id'] != owner) {
    throw const Problem('Sai hồ sơ món ăn.');
  }
  final values = {
    'owner_profile_id': owner,
    'name': f.name,
    'search_name': norm(f.name),
    'prep': f.prep,
    'category': f.category,
    'icon': f.icon,
    'updated_at': now,
  };
  if (existing.isEmpty) {
    await t.insert('foods', {'id': f.id, ...values});
  } else {
    await t.update('foods', values, where: 'id=?', whereArgs: [f.id]);
  }
  await t.insert('nutrition_sources', {
    'id': f.id,
    'source': f.source,
    'method': owner == null ? 'direct' : 'user_entered',
  }, conflictAlgorithm: ConflictAlgorithm.replace);
  await t.insert('food_nutrients', {
    'food_id': f.id,
    'nutrients': jsonEncode(f.per100.values),
    'data_version': f.source,
  }, conflictAlgorithm: ConflictAlgorithm.replace);
}

abstract interface class JournalRepository {
  Future<Journal> load();
  Future<void> commit(Meal meal, String operation);
  Future<void> remove(Meal meal);
  Future<void> saveFood(Food f);
  Future<void> saveMenu(FoodMenu menu);
  Future<void> removeMenu(String id);
  Future<void> favorite(Food f, bool save);
  Future<void> target(String date, Nutrition? value);
  Future<void> preferences(Json patch);
  Future<void> remember(Scan scan);
  Future<void> confirm(String id, Food f);
  Future<void> clear(String type, {String? id});
  Future<void> remind(String kind, int? minutes);
}

class LocalJournal implements JournalRepository {
  final Database db;
  final String profile, account;
  LocalJournal._(this.db, this.profile, this.account);
  static Future<LocalJournal> forUser(Database db, [String account = '']) =>
      db.transaction((t) async {
        final rows = await t.query(
          'profiles',
          where: 'remote_uid=?',
          whereArgs: [account],
        );
        if (rows.isNotEmpty) {
          return LocalJournal._(db, rows.first['id'] as String, account);
        }
        final id = uid();
        await t.insert('profiles', {
          'id': id,
          'remote_uid': account,
          'created_at': now,
        });
        await t.insert('settings', {
          'profile_id': id,
          'data': '{}',
          'updated_at': now,
        });
        return LocalJournal._(db, id, account);
      });
  Future<List<RowData>> mine(
    DatabaseExecutor t,
    String table, {
    String? orderBy,
  }) => t.query(
    table,
    where: 'profile_id=?',
    whereArgs: [profile],
    orderBy: orderBy,
  );
  Future<Json> prefs(DatabaseExecutor t) async =>
      decode((await mine(t, 'settings')).single['data']);
  @override
  Future<Journal> load() => db.transaction((t) async {
    final foods = await t.rawQuery(
      "SELECT f.*,n.nutrients,s.source FROM foods f JOIN food_nutrients n ON f.id=n.food_id JOIN nutrition_sources s ON f.id=s.id WHERE (f.owner_profile_id IS NULL OR f.owner_profile_id=?) AND NOT EXISTS (SELECT 1 FROM metadata WHERE key='hidden:' || f.id) ORDER BY f.updated_at DESC, f.name",
      [profile],
    );
    final entries = <String, List<Entry>>{};
    for (final r in await t.rawQuery(
      'SELECT i.* FROM meal_items i JOIN meals m ON m.id=i.meal_id WHERE m.profile_id=? ORDER BY i.rowid',
      [profile],
    )) {
      (entries[r['meal_id'] as String] ??= []).add(
        Entry(
          r['id'] as String,
          r['operation_id'] as String,
          Food.from(decode(r['food_snapshot'])),
          (r['weight_g'] as num).toDouble(),
          r['input_method'] as String,
          r['scan_id'] as String?,
        ),
      );
    }
    final meals = [
      for (final r in await mine(t, 'meals', orderBy: 'eaten_at_ms DESC'))
        Meal(
          r['id'] as String,
          r['meal_type'] as String,
          r['note'] as String,
          r['eaten_at_ms'] as int,
          r['tz_offset_min'] as int,
          entries[r['id']]!,
          revision: r['revision'] as int,
        ),
    ];
    final predictions = <String, List<Prediction>>{};
    for (final r in await t.rawQuery(
      'SELECT p.* FROM scan_predictions p JOIN scan_history h ON p.scan_id=h.id WHERE h.profile_id=? ORDER BY p.rank',
      [profile],
    )) {
      (predictions[r['scan_id'] as String] ??= []).add(
        Prediction(
          r['name'] as String,
          (r['score'] as num).toDouble(),
          r['food_id'] as String?,
        ),
      );
    }
    final scans = [
      for (final r in await mine(t, 'scan_history', orderBy: 'created_at DESC'))
        Scan(
          r['id'] as String,
          r['model_version'] as String,
          r['created_at'] as int,
          predictions[r['id']] ?? [],
          r['confirmed_name'] as String?,
          r['confirmed_food_id'] as String?,
          r['image'] as Uint8List?,
        ),
    ];
    return Journal(
      profile,
      [
        for (final r in foods)
          Food.from({...r, 'values': jsonDecode(r['nutrients'] as String)}),
      ],
      meals,
      [
        for (final r in await mine(t, 'menus', orderBy: 'updated_at DESC'))
          FoodMenu.from(decode(r['snapshot'])),
      ],
      scans,
      {
        for (final r in await mine(t, 'daily_goals'))
          r['effective_date'] as String: r['targets'] == null
              ? null
              : Nutrition.from(jsonDecode(r['targets'] as String)),
      },
      {for (final r in await mine(t, 'favorites')) r['food_id'] as String},
      await prefs(t),
      {
        for (final r in await mine(t, 'reminders'))
          r['meal_type'] as String: r['minutes'] as int,
      },
      await mine(t, 'sync_outbox', orderBy: 'created_at'),
    );
  });
  Future<bool> hasFood(
    DatabaseExecutor t,
    String id,
  ) async => (await t.rawQuery(
    'SELECT id FROM foods WHERE id=? AND (owner_profile_id IS NULL OR owner_profile_id=?)',
    [id, profile],
  )).isNotEmpty;

  Future<void> checkFood(DatabaseExecutor t, String id) async {
    if (!await hasFood(t, id)) {
      throw const Problem('Món đã bị xóa hoặc thuộc hồ sơ khác.');
    }
  }

  Future<void> queue(
    DatabaseExecutor t,
    String entity,
    Json? payload, {
    bool force = false,
  }) async {
    if (account.isEmpty || (!force && (await prefs(t))['sync'] != true)) return;
    final revisions = await t.rawQuery(
      'SELECT revision FROM revisions WHERE profile_id=? AND entity=?',
      [profile, entity],
    );
    final existing = await t.query(
      'sync_outbox',
      where: 'profile_id=? AND entity=?',
      whereArgs: [profile, entity],
    );
    final conflict = existing.firstOrNull?['status'] == 'conflict';
    await t.insert('sync_outbox', {
      'id': uid(),
      'entity': entity,
      'profile_id': profile,
      'created_at': now,
      'payload': payload == null ? null : jsonEncode(payload),
      'base_revision': revisions.firstOrNull?['revision'] ?? 0,
      'status': conflict ? 'conflict' : 'pending',
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> commit(Meal meal, String operation) => db.transaction((t) async {
    final key = {
      'profile_id': profile,
      'operation_id': operation,
      'created_at': now,
    };
    if ((await t.query(
      'mutation_receipts',
      where: 'profile_id=? AND operation_id=?',
      whereArgs: [profile, operation],
    )).isNotEmpty) {
      return;
    }
    await writeMeal(t, meal);
    await t.insert('mutation_receipts', key);
    await queue(t, 'meals_${meal.id}', cloudMeal(meal));
  });
  Json cloudMeal(Meal meal) => {
    ...meal.json,
    'items': [for (final e in meal.items) e.json..remove('scan')],
  };
  Future<void> writeMeal(
    DatabaseExecutor t,
    Meal meal, {
    bool remote = false,
  }) async {
    final found = await t.query('meals', where: 'id=?', whereArgs: [meal.id]);
    final version = (found.firstOrNull?['revision'] ?? 0) as int;
    if ((found.isNotEmpty && found.first['profile_id'] != profile) ||
        (!remote && version != meal.revision)) {
      throw const Problem('Bữa đã thay đổi. Hãy mở lại nhật ký.');
    }
    final values = {
      'profile_id': profile,
      'eaten_at_ms': meal.utc,
      'local_date': meal.date,
      'tz_offset_min': meal.offset,
      'meal_type': meal.type,
      'note': meal.note,
      'revision': version + 1,
      'updated_at': now,
    };
    // An existing entry can retain its snapshot after the catalog food is gone.
    final detached = <String, String>{};
    if (found.isEmpty) {
      await t.insert('meals', {'id': meal.id, ...values, 'created_at': now});
    } else {
      if (!remote) {
        for (final row in await t.query(
          'meal_items',
          columns: ['id', 'food_snapshot'],
          where: 'meal_id=? AND food_id IS NULL',
          whereArgs: [meal.id],
        )) {
          detached[row['id'] as String] = row['food_snapshot'] as String;
        }
      }
      await t.update('meals', values, where: 'id=?', whereArgs: [meal.id]);
      await t.delete('meal_items', where: 'meal_id=?', whereArgs: [meal.id]);
    }
    for (final e in meal.items) {
      final linked = await hasFood(t, e.food.id);
      final snapshot = jsonEncode(e.food.json);
      if (!remote && !linked && detached[e.id] != snapshot) {
        throw const Problem('Món đã bị xóa hoặc thuộc hồ sơ khác.');
      }
      if (e.scan != null &&
          (await t.query(
            'scan_history',
            where: 'id=? AND profile_id=?',
            whereArgs: [e.scan, profile],
          )).isEmpty) {
        throw const Problem('Lần quét không còn tồn tại.');
      }
      final n = e.total;
      await t.insert('meal_items', {
        'id': e.id,
        'meal_id': meal.id,
        'operation_id': e.operation,
        'food_id': linked ? e.food.id : null,
        'scan_id': e.scan,
        'input_method': e.method,
        'food_snapshot': snapshot,
        'weight_g': e.grams,
        'kcal': n[0],
        'protein_g': n[1],
        'carbs_g': n[2],
        'fat_g': n[3],
      });
    }
  }

  @override
  Future<void> remove(Meal meal) => db.transaction((t) async {
    final changed = await t.delete(
      'meals',
      where: 'profile_id=? AND id=? AND revision=?',
      whereArgs: [profile, meal.id, meal.revision],
    );
    if (changed != 1) {
      throw const Problem('Bữa đã thay đổi. Hãy mở lại nhật ký.');
    }
    await queue(t, 'meals_${meal.id}', null);
  });
  @override
  Future<void> saveMenu(FoodMenu menu) => db.transaction((t) async {
    for (final dish in menu.dishes) {
      final other = await t.query(
        'foods',
        columns: ['id'],
        where: 'id=? AND owner_profile_id IS NOT NULL AND owner_profile_id<>?',
        whereArgs: [dish.food.id, profile],
      );
      if (other.isNotEmpty) throw const Problem('Món thuộc hồ sơ khác.');
    }
    await applyMenu(t, menu.id, menu);
    await queue(t, 'menus_${menu.id}', menu.json);
  });

  @override
  Future<void> removeMenu(String id) => db.transaction((t) async {
    await applyMenu(t, id, null);
    await queue(t, 'menus_$id', null);
  });

  Future<void> applyMenu(DatabaseExecutor t, String id, FoodMenu? menu) async {
    if (menu == null) {
      await t.delete(
        'menus',
        where: 'profile_id=? AND id=?',
        whereArgs: [profile, id],
      );
      return;
    }
    if (menu.id != id) throw const Problem('Sai mã thực đơn.');
    await t.insert('menus', {
      'profile_id': profile,
      'id': id,
      'snapshot': jsonEncode(menu.json),
      'updated_at': now,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> saveFood(Food f) => db.transaction((t) async {
    await putFood(t, f, profile);
    await queue(t, 'customFoods_${f.id}', f.json);
  });
  @override
  Future<void> favorite(Food f, bool save) => db.transaction((t) async {
    await checkFood(t, f.id);
    await applyFavorite(t, f.id, save);
    await queue(t, 'favorites_${f.id}', save ? {'id': f.id} : null);
  });
  Future<void> applyFavorite(DatabaseExecutor t, String id, bool save) async {
    if (save) {
      await t.insert('favorites', {
        'profile_id': profile,
        'food_id': id,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    } else {
      await t.delete(
        'favorites',
        where: 'profile_id=? AND food_id=?',
        whereArgs: [profile, id],
      );
    }
  }

  @override
  Future<void> target(String date, Nutrition? value) =>
      db.transaction((t) async {
        if (value != null &&
            (value.values.every((x) => x == null) ||
                value.values.any((v) => v != null && v <= 0))) {
          throw const Problem('Cần ít nhất một mục tiêu dương.');
        }
        await applyGoal(t, date, value);
        await queue(t, 'goals_$date', {'values': value?.values});
      });
  Future<void> applyGoal(
    DatabaseExecutor t,
    String date,
    Nutrition? value,
  ) async {
    await t.insert('daily_goals', {
      'profile_id': profile,
      'effective_date': date,
      'targets': value == null ? null : jsonEncode(value.values),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> preferences(Json patch) => db.transaction((t) async {
    final v = await prefs(t)
      ..addAll(patch);
    if (v['history'] != true) v['images'] = false;
    if (account.isEmpty) v['sync'] = false;
    await t.update(
      'settings',
      {'data': jsonEncode(v), 'updated_at': now},
      where: 'profile_id=?',
      whereArgs: [profile],
    );
    if (patch.containsKey('name') || patch.containsKey('dark')) {
      await queue(t, 'settings_preferences', {
        'name': v['name'] ?? '',
        'dark': v['dark'] ?? false,
      });
    }
  });
  @override
  Future<void> remember(Scan scan) => db.transaction((t) async {
    final settings = await prefs(t);
    if (settings['history'] != true) return;
    await t.insert('scan_history', {
      'profile_id': profile,
      'id': scan.id,
      'model_version': scan.model,
      'created_at': scan.created,
      'image': settings['images'] == true ? scan.photo : null,
    });
    for (final (rank, p) in scan.predictions.indexed) {
      await t.insert('scan_predictions', {
        'scan_id': scan.id,
        'rank': rank,
        'name': p.name,
        'score': p.score,
        'food_id': p.foodId,
      });
    }
  });
  @override
  Future<void> confirm(String id, Food f) => db.transaction((t) async {
    await checkFood(t, f.id);
    await t.update(
      'scan_history',
      {'confirmed_name': f.name, 'confirmed_food_id': f.id},
      where: 'id=? AND profile_id=?',
      whereArgs: [id, profile],
    );
  });
  @override
  Future<void> clear(String type, {String? id}) => db.transaction((t) async {
    if (type == 'all') {
      await t.delete('profiles', where: 'id=?', whereArgs: [profile]);
      return;
    }
    if (type == 'images') {
      await t.update(
        'scan_history',
        {'image': null},
        where: 'profile_id=?',
        whereArgs: [profile],
      );
    } else if (type == 'history') {
      await t.delete(
        'scan_history',
        where: 'profile_id=?${id == null ? "" : " AND id=?"}',
        whereArgs: [profile, ?id],
      );
    } else if (type == 'diary') {
      for (final r in await mine(t, 'meals')) {
        await queue(t, 'meals_${r["id"]}', null);
      }
      await t.delete('meals', where: 'profile_id=?', whereArgs: [profile]);
    }
  });
  @override
  Future<void> remind(String kind, int? minutes) => db.transaction((t) async {
    await t.delete(
      'reminders',
      where: 'profile_id=? AND meal_type=?',
      whereArgs: [profile, kind],
    );
    if (minutes != null) {
      await t.insert('reminders', {
        'profile_id': profile,
        'meal_type': kind,
        'minutes': minutes,
      });
    }
  });
}
