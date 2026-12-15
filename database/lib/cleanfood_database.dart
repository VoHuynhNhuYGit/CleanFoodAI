import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

const _root = 'packages/cleanfood_database';
const schemaAsset = '$_root/data/schema.sql';
const nutritionAsset = '$_root/data/nutrition.json';
const mappingAsset = '$_root/data/mapping.json';
const _steps = [schemaAsset, '$_root/migrations/002.sql'];
const schemaVersion = 2;

// sqflite runs both callbacks within its transaction. These scripts contain
// simple DDL statements only, without triggers or embedded semicolons.
Future<void> migrateJournal(Database db, int from, int to) async {
  if (from < 0 || from > to || to > _steps.length) {
    throw StateError('Unsupported database migration $from -> $to');
  }
  for (var version = from; version < to; version++) {
    final sql = await rootBundle.loadString(_steps[version]);
    for (final statement in sql.split(';')) {
      if (statement.trim().isNotEmpty) await db.execute(statement);
    }
  }
}
