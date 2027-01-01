import 'dart:io';

import 'package:cleanfoodai/data/cloud.dart';
import 'package:cleanfoodai/data/repository.dart';
import 'package:cleanfoodai/domain/models.dart';
import 'package:cleanfood_database/cleanfood_database.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'food_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  test('Nâng SQLite v1 giữ snapshot và hồ sơ cũ', () async {
    final dir = await Directory.systemTemp.createTemp('cleanfood-test-');
    final path = '${dir.path}/journal.db';
    addTearDown(() async {
      await databaseFactoryFfi.deleteDatabase(path);
      await dir.delete();
    });
    final sql = await rootBundle.loadString(schemaAsset);
    final first = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, v) async {
          for (final statement in sql.split(';')) {
            if (statement.trim().isNotEmpty) await db.execute(statement);
          }
        },
      ),
    );
    final old = await LocalJournal.forUser(first);
    final f = Food(
      uid(),
      'Thử nâng cấp',
      'Tự nhập',
      '',
      '',
      'Tự nhập',
      Nutrition([100, null, null, null]),
    );
    await old.saveFood(f);
    final op = uid();
    await old.commit(
      Meal(uid(), 'snack', '', now, 420, [Entry(uid(), op, f, 125, 'manual')]),
      op,
    );
    await first.close();
    final db = await openJournal(factory: databaseFactoryFfi, path: path);
    addTearDown(db.close);
    final journal = await (await LocalJournal.forUser(db)).load();
    expect(await db.getVersion(), schemaVersion);
    expect(journal.profile, old.profile);
    expect(journal.meals.single.summary.total[0], 125);
    expect(journal.foods.single.id, f.id);
    expect(await db.rawQuery('PRAGMA foreign_key_check'), isEmpty);
  });
  test('V2 bỏ món có sẵn, giữ món riêng, lịch sử và sửa được bữa cũ', () async {
    final dir = await Directory.systemTemp.createTemp('cleanfood-v2-');
    final path = '${dir.path}/journal.db';
    addTearDown(() async {
      await databaseFactoryFfi.deleteDatabase(path);
      await dir.delete();
    });
    final old = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (db, version) => migrateJournal(db, 0, version),
      ),
    );
    final guest = await LocalJournal.forUser(old);
    final other = await LocalJournal.forUser(old, 'other');
    await old.insert('metadata', {'key': 'seed', 'value': 'usda-1'});
    await putFood(old, legacyFood, null);
    final own = personalFood();
    await guest.saveFood(own);
    await guest.favorite(own, true);
    await other.favorite(legacyFood, true);
    final scan = uid();
    await guest.preferences({'history': true});
    await guest.remember(
      Scan(
        scan,
        'v1',
        now,
        [Prediction('pho', .9, legacyFood.id)],
        null,
        null,
        null,
      ),
    );
    await guest.confirm(scan, legacyFood);
    final meal = Meal(uid(), 'lunch', '', now, 420, [
      Entry(uid(), uid(), legacyFood, 200, 'scan', scan),
    ]);
    await guest.commit(meal, uid());
    await old.close();

    final db = await openJournal(factory: databaseFactoryFfi, path: path);
    final repo = await LocalJournal.forUser(db);
    final journal = await repo.load();
    expect(journal.foods.single.id, own.id);
    expect(journal.favorites, {own.id});
    expect(journal.scans.single.choice, legacyFood.name);
    final saved = journal.meals.single;
    expect(saved.items.single.scan, scan);
    expect(saved.summary.total[0], 154);
    final account = await LocalJournal.forUser(db, 'other');
    await reconcile(account, 'favorites_${legacyFood.id}', {
      'revision': 1,
      'value': {'id': legacyFood.id},
    });
    expect((await account.load()).foods, isEmpty);
    expect((await account.load()).favorites, isEmpty);
    await expectLater(account.commit(meal, uid()), throwsA(isA<Problem>()));
    await repo.commit(
      saved.revise([saved.items.single.change(legacyFood, 100)]),
      uid(),
    );
    await db.close();
    final reopened = await openJournal(factory: databaseFactoryFfi, path: path);
    addTearDown(reopened.close);
    final result = await (await LocalJournal.forUser(reopened)).load();
    expect(result.meals.single.summary.total[0], 77);
    expect(result.foods.single.id, own.id);
    expect(await reopened.rawQuery('PRAGMA foreign_key_check'), isEmpty);
  });
  test(
    'Đồng bộ chọn phiên bản, giữ thay đổi mới và ngăn hồi sinh bữa đã xóa',
    () async {
      final db = await openJournal(
        factory: databaseFactoryFfi,
        path: inMemoryDatabasePath,
      );
      addTearDown(db.close);
      final r = await LocalJournal.forUser(db, 'local-account');
      final guest = await LocalJournal.forUser(db);
      final f = legacyFood;
      await putFood(db, f, null);
      await guest.preferences({'sync': true});
      await guest.favorite(f, true);
      expect((await guest.load()).pending, isEmpty);
      await r.preferences({'sync': true});
      final m = Meal(uid(), 'lunch', '', now, 420, [
        Entry(uid(), uid(), f, 200, 'manual'),
      ]);
      final key = 'meals_${m.id}';
      final remote = {'revision': 1, 'value': m.json};
      await reconcile(r, key, remote);
      await reconcile(r, key, remote);
      final stored = (await r.load()).meals.single;
      expect(stored.summary.total[0], 154);
      expect((await guest.load()).meals, isEmpty);
      await r.commit(
        stored.revise([stored.items.single.change(f, 100)]),
        uid(),
      );
      final latest = {'revision': 2, 'value': m.json};
      await reconcile(r, key, latest);
      final conflict = (await r.load()).pending.single;
      expect(conflict['status'], 'conflict');
      expect((await r.load()).meals.single.summary.total[0], 77);
      await reconcile(
        r,
        key,
        latest,
        keep: true,
        expected: conflict['id'] as String,
      );
      final next = (await r.load()).pending.single;
      expect(next['base_revision'], 2);
      expect(next['id'], isNot(conflict['id']));
      final removal = {'revision': 3, 'value': null, 'deleted': true};
      await reconcile(r, key, removal);
      await expectLater(
        reconcile(
          r,
          key,
          removal,
          keep: false,
          expected: conflict['id'] as String,
        ),
        throwsA(isA<Problem>()),
      );
      await reconcile(
        r,
        key,
        removal,
        keep: false,
        expected: next['id'] as String,
      );
      await reconcile(r, key, latest);
      expect((await r.load()).pending, isEmpty);
      expect((await r.load()).meals, isEmpty);
      expect((await guest.load()).favorites, contains(f.id));
      expect(await db.rawQuery('PRAGMA foreign_key_check'), isEmpty);
    },
  );
}
