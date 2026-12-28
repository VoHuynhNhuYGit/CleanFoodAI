import 'package:cleanfoodai/app.dart';
import 'package:cleanfoodai/data/repository.dart';
import 'package:cleanfoodai/domain/models.dart';
import 'package:cleanfoodai/features/recognition/service.dart';
import 'package:cleanfoodai/view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  test('Xếp hạng không tự gán món chưa có nguồn', () {
    final f = Food(
      'a',
      'Phở',
      'Món ăn',
      '',
      '',
      'FDC',
      Nutrition([77, 5, 8, 3]),
    );
    final predictions = ranked(
      [0, .6, .4],
      ['none', 'x', 'Pho'],
      {'pho': 'a'},
      [f],
    );
    expect(predictions.first.foodId, isNull);
    expect(predictions.last.foodId, 'a');
    expect(ranked([.9, .1], ['baba-nau-chuoi-dau', 'x'], {}, []).first.name,
        'Ba ba nấu chuối đậu');
  });
  testWidgets('Bố cục 6 kích thước và các tuyến chính', (tester) async {
    final m = JournalModel();
    await tester.runAsync(() async {
      m.database = await openJournal(
        factory: databaseFactoryFfi,
        path: inMemoryDatabasePath,
      );
      m.repo = await LocalJournal.forUser(m.database!);
      await m.reload();
    });
    tester.view.devicePixelRatio = 1;
    addTearDown(() async {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      await m.database!.close();
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [vm.overrideWith((ref) => m)],
        child: const CleanFoodApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hôm nay bạn ăn gì?'), findsOneWidget);
    for (final width in [360, 390, 768, 1024, 1440, 1920]) {
      tester.view.physicalSize = Size(width.toDouble(), 880);
      for (final d in destinations) {
        routes.go(d.$1);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$width ${d.$1}');
      }
    }
    routes.go('/foods');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'pho thit');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Phở thịt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chọn khẩu phần'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('200 g'));
    await tester.pumpAndSettle();
    expect(find.text('154 kcal'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
