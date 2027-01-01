import 'package:cleanfoodai/app.dart';
import 'package:cleanfoodai/core/theme.dart';
import 'package:cleanfoodai/data/repository.dart';
import 'package:cleanfoodai/domain/models.dart';
import 'package:cleanfoodai/view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'food_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  test('Danh mục mới, ẩn món, bỏ qua phiên bản cũ và giữ snapshot', () async {
    final db = await openJournal(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    addTearDown(db.close);
    final repo = await LocalJournal.forUser(db);
    expect((await repo.load()).foods, isEmpty);
    final food = legacyFood;
    await applyCatalog(db, {
      'revision': 1,
      'changes': {food.id: food.json},
    });
    final op = uid();
    await repo.commit(
      Meal(uid(), 'lunch', '', now, 420, [
        Entry(uid(), op, food, 200, 'library'),
      ]),
      op,
    );
    final patch = {
      'revision': 2,
      'changes': {
        food.id: {
          ...food.json,
          'values': [120, 5, 10, null],
        },
      },
    };
    await applyCatalog(db, patch);
    expect((await repo.load()).byId(food.id)!.per100[0], 120);
    await applyCatalog(db, {
      'revision': 3,
      'changes': {food.id: null},
    });
    await applyCatalog(db, patch);
    final journal = await repo.load();
    expect(journal.byId(food.id), isNull);
    expect(journal.meals.single.summary.total[0], 154);
    expect(await db.rawQuery('PRAGMA foreign_key_check'), isEmpty);
  });

  testWidgets('Quản trị responsive, tìm kiếm, hủy, khóa và mở khóa', (
    tester,
  ) async {
    final m = JournalModel();
    addTearDown(m.dispose);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    bool locked = false;
    int writes = 0;
    Future<Json> call(String method, Json data) async {
      if (method == 'adminStats') {
        return {'meals': 3, 'scanned': 1, 'reports': 0};
      }
      if (method == 'adminReports') return {'reports': []};
      if (method == 'adminSetDisabled') {
        writes++;
        locked = data['disabled'];
        return {'disabled': locked};
      }
      final found = data['query'] != 'zzz';
      return {
        'total': 2,
        'matched': found ? 2 : 0,
        'disabled': locked ? 1 : 0,
        'users': [
          if (found)
            for (final admin in [false, true])
              {
                'uid': admin ? 'admin' : 'user',
                'admin': admin,
                'disabled': !admin && locked,
                'displayName': admin ? 'Quản trị' : 'Người dùng thử',
                'email': 'longlonglongemail@example.test',
                'verified': false,
              },
        ],
      };
    }

    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(false),
        locale: const Locale('vi'),
        supportedLocales: const [Locale('vi')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(
          body: AdminDashboard(request: call, model: m),
        ),
      ),
    );
    for (final width in [360, 390, 768, 920, 1280]) {
      tester.view.physicalSize = Size(width.toDouble(), 1100);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'width $width');
      expect(find.byTooltip('Khóa tài khoản'), findsOneWidget);
    }
    await tester.enterText(find.byType(TextField).first, 'zzz');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('Không tìm thấy tài khoản phù hợp.'), findsOneWidget);
    await tester.tap(find.byTooltip('Xóa tìm kiếm'));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    for (final choice in ['Hủy', 'Khóa', 'Mở khóa']) {
      await tester.tap(
        find.byTooltip(locked ? 'Mở khóa tài khoản' : 'Khóa tài khoản'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(choice));
      await tester.pumpAndSettle();
      if (choice == 'Hủy') expect(writes, 0);
    }
    expect(writes, 2);
    expect(locked, false);
    await tester.tap(find.text('Phản hồi AI').last);
    await tester.pumpAndSettle();
    expect(find.text('Chưa có phản hồi AI.'), findsOneWidget);
  });
}
