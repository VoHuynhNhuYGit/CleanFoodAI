import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:sqflite/sqflite.dart';

DatabaseFactory get platformFactory => databaseFactoryFfiWeb;
Future<String> platformPath() async => 'cleanfood.db';
