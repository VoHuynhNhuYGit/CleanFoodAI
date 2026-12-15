import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

Future<void> releaseTemp(String file) async {
  final temp = await getTemporaryDirectory();
  final image = File(file);
  if (!await image.exists()) return;
  final origin = await image.resolveSymbolicLinks();
  if (path.isWithin(await temp.resolveSymbolicLinks(), origin)) {
    await image.delete();
  }
}
