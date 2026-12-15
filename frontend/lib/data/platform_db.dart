import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

DatabaseFactory get platformFactory => databaseFactory;
Future<String> platformPath() async =>
    p.join(await getDatabasesPath(), 'cleanfood.db');
