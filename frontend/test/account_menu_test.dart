import 'dart:async';
import 'package:cleanfoodai/data/cloud.dart';
import 'package:cleanfoodai/data/repository.dart';
import 'package:cleanfoodai/domain/models.dart';
import 'package:cleanfoodai/view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'food_fixture.dart';

class TestCloud extends Cloud {
  final events = StreamController<String>.broadcast(sync: true);
  @override
  String uid = '';
  @override
  Stream<String> get accountChanges => events.stream;
  @override
  Future<void> init() async => active = true;
  @override
  Future<int> refreshCatalog(Database local) async => 0;
  @override
  Future<bool> checkAdmin({bool refresh = false}) async => false;
  void switchTo(String id) {
    uid = id;
    events.add(id);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  late Database db;
  setUp(() async {
    db = await openJournal(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    addTearDown(db.close);
  });
  test('Khách → A → B → Khách → A tách món, lịch sử và kế hoạch', () async {
    final cloud = TestCloud();
    final m = JournalModel(service: cloud)..database = db;
    addTearDown(cloud.events.close);
    addTearDown(m.dispose);
    await m.init();
    Future<void> switchTo(String id) async {
      final ready = Completer<void>();
      void check() {
        if (m.account == id && m.data != null && !ready.isCompleted) {
          ready.complete();
        }
      }

      m.addListener(check);
      cloud.switchTo(id);
      expect(m.data, isNull);
      await ready.future.timeout(const Duration(seconds: 5));
      m.removeListener(check);
    }

    final guest = personalFood();
    await m.save((r) => r.saveFood(guest));
    await switchTo('A');
    expect(m.j.foods, isEmpty);
    final dish = personalFood();
    await m.save((r) => r.saveFood(dish));
    final meal = Meal(uid(), 'breakfast', '', now, 420, [
      Entry(uid(), uid(), dish, 200, 'manual'),
    ]);
    await m.save((r) => r.commit(meal, uid()));
    final template = FoodMenu(
      uid(),
      'Buổi sáng',
      null,
      FoodMenu.fromMeals(m.j.meals),
    );
    final plan = FoodMenu(uid(), template.name, '2028-05-05', template.dishes);
    await m.save((r) => r.saveMenu(template));
    await m.save((r) => r.saveMenu(plan));
    expect(m.j.on(DateTime(2028, 5, 5)), isEmpty);
    expect(m.j.meals.single.summary.total[0], 154);
    final delayed = Completer<void>();
    final old = m.save((r) async {
      await delayed.future;
      await r.preferences({'name': 'A'});
    });
    await switchTo('B');
    delayed.complete();
    await old;
    expect(m.j.settings['name'], isNull);
    expect(m.j.foods, isEmpty);
    expect(m.j.meals, isEmpty);
    expect(m.j.menus, isEmpty);
    await expectLater(
      m.save((r) => r.saveMenu(template)),
      throwsA(isA<Problem>()),
    );
    await m.save((r) => r.saveFood(personalFood()));
    await switchTo('');
    expect(m.j.foods.single.id, guest.id);
    expect(m.j.menus, isEmpty);
    await switchTo('A');
    expect(m.j.settings['name'], 'A');
    expect(m.j.foods.single.id, dish.id);
    expect(m.j.menus.length, 2);
    await m.save((r) => r.removeMenu(template.id));
    expect(m.j.menus.single.date, plan.date);
    expect(m.j.meals.single.items.single.grams, 200);
    await m.save((r) => r.clear('diary'));
    expect(m.j.menus.single.dishes.single.food.name, dish.name);
    final a = m.repo;
    await switchTo('');
    await a.clear('all');
    expect(await db.query('menus'), isEmpty);
    expect(await db.rawQuery('PRAGMA foreign_key_check'), isEmpty);
  });

  test('Thực đơn đồng bộ theo UID, thử lại, xóa và từ chối ngày sai', () async {
    final a = await LocalJournal.forUser(db, 'A');
    final b = await LocalJournal.forUser(db, 'B');
    final menu = FoodMenu(uid(), 'Sáng', null, [
      MenuDish('breakfast', personalFood(), 100),
    ]);
    expect(
      () => FoodMenu(uid(), 'Sai', '2027-02-29', menu.dishes),
      throwsA(isA<Problem>()),
    );
    final key = 'menus_${menu.id}';
    final message = {'revision': 1, 'value': menu.json};
    await reconcile(a, key, message);
    await reconcile(a, key, message);
    expect((await a.load()).menus.single.name, menu.name);
    expect((await b.load()).menus, isEmpty);
    await reconcile(a, key, {'revision': 2, 'deleted': true, 'value': null});
    await reconcile(a, key, message);
    expect((await a.load()).menus, isEmpty);
    await b.preferences({'sync': true});
    await b.saveMenu(menu);
    expect((await b.load()).pending.single['entity'], key);
    await b.removeMenu(menu.id);
    expect((await b.load()).pending.single['payload'], isNull);
    expect((await a.load()).pending, isEmpty);
  });
}
