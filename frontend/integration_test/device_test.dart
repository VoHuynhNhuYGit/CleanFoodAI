import 'package:cleanfoodai/data/repository.dart';
import 'package:cleanfoodai/domain/models.dart';
import 'package:cleanfoodai/features/recognition/service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:image/image.dart' as img;
import 'package:sqflite/sqflite.dart';
import '../test/food_fixture.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Ảnh thử → TFLite → sửa món → khẩu phần → lưu → mở lại', (
    tester,
  ) async {
    final path = '${await getDatabasesPath()}/${uid()}.db';
    var db = await openJournal(path: path);
    try {
      var repo = await LocalJournal.forUser(db);
      await repo.preferences({'history': true, 'images': false});
      final jpeg = prepare((
        img.encodeJpg(img.Image(width: 160, height: 170)),
        1,
        false,
      ));
      final recognition = DeviceRecognition();
      final catalog = (await repo.load()).foods;
      final output = await recognition.recognize(jpeg, catalog);
      expect(output.length, lessThanOrEqualTo(3));
      final id = uid(), op = uid();
      await repo.remember(
        Scan(id, modelVersion, now, output, null, null, jpeg),
      );
      expect(catalog, isEmpty);
      final food = personalFood();
      await repo.saveFood(food);
      await repo.confirm(id, food);
      expect((await repo.load()).meals, isEmpty);
      final item = Entry(uid(), op, food, 200, 'scan', id);
      final meal = Meal(uid(), 'lunch', '', now, 420, [item]);
      await repo.commit(meal, op);
      await repo.commit(meal, op);
      await db.close();
      db = await openJournal(path: path);
      repo = await LocalJournal.forUser(db);
      final j = await repo.load();
      expect(j.meals.single.summary.total[0], 154);
      expect(j.scans.single.photo, isNull);
      expect(j.scans.single.choice, 'Phở thịt');
      await repo.clear('history');
      expect((await repo.load()).meals.single.items.single.scan, isNull);
      await repo.remove(j.meals.single);
      expect((await repo.load()).meals, isEmpty);
    } finally {
      await db.close();
      await deleteDatabase(path);
    }
  });
}
