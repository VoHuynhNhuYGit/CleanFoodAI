import 'package:cleanfoodai/data/repository.dart';
import 'package:cleanfoodai/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  test('SQLite, rollback, hai hồ sơ, snapshot, hiệu lực và retry', () async {
    final db = await openJournal(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    addTearDown(db.close);
    final a = await LocalJournal.forUser(db);
    final b = await LocalJournal.forUser(db, 'second');
    final f = Food(
      uid(),
      'Món thử',
      'Tự nhập',
      '',
      '',
      'Tự nhập',
      Nutrition([110, 7, 12, null]),
    );
    await a.saveFood(f);
    final op = uid();
    final e = Entry(uid(), op, f, 400, 'manual');
    final m = Meal(
      uid(),
      'lunch',
      '',
      DateTime.utc(2026, 1, 1, 18).millisecondsSinceEpoch,
      420,
      [e],
    );
    expect(m.date, '2026-01-02');
    await expectLater(b.commit(m, op), throwsA(isA<Problem>()));
    expect((await b.load()).meals, isEmpty);
    await a.commit(m, op);
    await a.commit(m, op);
    await a.saveFood(
      Food(
        f.id,
        'Món mới',
        'Tự nhập',
        '',
        '',
        'Tự nhập',
        Nutrition([100, 0, 0, 0]),
      ),
    );
    final saved = (await a.load()).meals.single;
    expect(saved.summary.total[0], 440);
    await a.commit(
      saved.revise([saved.items.single.change(saved.items.single.food, 200)]),
      uid(),
    );
    await expectLater(a.commit(saved, uid()), throwsA(isA<Problem>()));
    await a.target('2026-01-02', Nutrition([1800, null, null, null]));
    await a.target('2026-01-03', null);
    final value = await a.load();
    final period = Period(
      value.meals,
      DateTime(2026, 1, 1),
      DateTime(2026, 1, 4),
    );
    expect(period.average(0), 220);
    expect(period.days(3), 0);
    expect(period.summary.shares, isEmpty);
    expect(value.goal(DateTime(2026, 1, 3)), isNull);
    expect(value.goal(DateTime(2026, 1, 2))![0], 1800);
    await a.remove(value.meals.single);
    expect(await db.query('meal_items'), isEmpty);
    expect(await db.rawQuery('PRAGMA foreign_key_check'), isEmpty);
  });
}
