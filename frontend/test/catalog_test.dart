import 'dart:convert';
import 'dart:io';
import 'package:cleanfoodai/data/repository.dart';
import 'package:cleanfoodai/features/recognition/service.dart';
import 'package:cleanfood_database/cleanfood_database.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  test('B0 seed, upgrade and reopen', () async {
    final dir = await Directory.systemTemp.createTemp('b0-test-');
    final path = '${dir.path}/journal.db';
    addTearDown(() => dir.delete(recursive: true));
    Future<Database> open() =>
        openJournal(factory: databaseFactoryFfi, path: path);
    final first = await open();
    await first.delete('foods', where: 'id=?', whereArgs: ['9900001']);
    await first.update('metadata', {'value': 'usda-1'}, where: "key='seed'");
    await first.close();
    final db = await open();
    final journal = await (await LocalJournal.forUser(db)).load();
    expect(journal.foods.length, 158);
    final labels = const LineSplitter().convert(
      await rootBundle.loadString('assets/models/labels.txt'),
    );
    final mapping =
        jsonDecode(await rootBundle.loadString(mappingAsset))
            as Map<String, dynamic>;
    expect(mapping.keys.toSet(), labels.toSet());
    expect(labels.length, 103);
    for (final id in mapping.values) {
      expect(journal.byId(id), isNotNull);
    }
    expect(journal.foods.where((f) => f.per100[0] == null).length, 3);
    expect(
      ranked([1], ['tiet-canh'], mapping, journal.foods).single.foodId,
      isNull,
    );
    expect(
      ranked([1], ['banh-bao'], mapping, journal.foods).single.foodId,
      '9900001',
    );
    expect(await db.rawQuery('PRAGMA foreign_key_check'), isEmpty);
    await db.close();
    final reopened = await open();
    expect((await reopened.query('foods')).length, 158);
    await reopened.close();
  });
}
