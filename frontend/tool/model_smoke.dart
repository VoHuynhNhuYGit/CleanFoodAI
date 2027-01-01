// Run with flutter run -t tool/model_smoke.dart -d <device>.
import 'package:cleanfoodai/features/recognition/service.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final image = img.Image(width: 320, height: 240);
  final result = await DeviceRecognition().recognize(img.encodeJpg(image), []);
  if (result.length != 3 || result.first.score <= 0) {
    throw StateError('Expected three predictions');
  }
  final message =
      '$modelVersion OK: ${result.first.name} ${result.first.score}';
  debugPrint(message);
  runApp(
    MaterialApp(
      home: Scaffold(body: Center(child: Text(message))),
    ),
  );
}
