import 'dart:io';

import 'package:cleanfoodai/data/cloud.dart';
import 'package:cleanfoodai/data/repository.dart';
import 'package:cleanfoodai/domain/models.dart';
import 'package:cleanfood_database/cleanfood_database.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  test('Nâng SQLite v1 lên v2 giữ snapshot và hồ sơ cũ', () async {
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
    expect(await db.getVersion(), 2);
    expect(journal.profile, old.profile);
    expect(journal.meals.single.summary.total[0], 125);
    expect(journal.foods.any((v) => v.id == '2707124'), isTrue);
    expect(await db.rawQuery('PRAGMA foreign_key_check'), isEmpty);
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
      final f = (await r.load()).foods.firstWhere((v) => v.id == '2707124');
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
