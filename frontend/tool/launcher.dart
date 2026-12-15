import 'dart:io';
import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  test('Render CleanFoodAI launcher mark', () async {
    final rec = PictureRecorder(),
        p = Paint()
          ..color = const Color(0xffffffff)
          ..strokeWidth = 5
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
    final canvas = Canvas(rec);
    canvas.scale(10.24);
    canvas.drawColor(const Color(0xff286547), BlendMode.src);
    for (int i = 0; i < 4; i++) {
      canvas.drawPath(
        Path()
          ..moveTo(21, 35)
          ..lineTo(21, 27)
          ..quadraticBezierTo(21, 21, 27, 21)
          ..lineTo(35, 21),
        p,
      );
      canvas.translate(100, 0);
      canvas.rotate(1.57079632679);
    }
    canvas.drawPath(
      Path()
        ..moveTo(36, 62)
        ..cubicTo(21, 35, 56, 40, 69, 29)
        ..cubicTo(75, 57, 60, 75, 40, 65)
        ..lineTo(58, 44)
        ..close(),
      Paint()..color = const Color(0xffcef3b0),
    );
    final image = await rec.endRecording().toImage(1024, 1024);
    final raw = await image.toByteData(format: ImageByteFormat.png);
    final original = img
        .decodePng(raw!.buffer.asUint8List())!
        .convert(numChannels: 3);
    void write(String path, int size) => File(path).writeAsBytesSync(
      img.encodePng(
        img.copyResize(
          original,
          width: size,
          interpolation: img.Interpolation.average,
        ),
      ),
    );
    write('web/favicon.png', 48);
    for (final n in [192, 512]) {
      write('web/icons/Icon-$n.png', n);
      write('web/icons/Icon-maskable-$n.png', n);
    }
    for (final (label, n) in [
      ('mdpi', 48),
      ('hdpi', 72),
      ('xhdpi', 96),
      ('xxhdpi', 144),
      ('xxxhdpi', 192),
    ]) {
      write('android/app/src/main/res/mipmap-$label/ic_launcher.png', n);
    }
    for (final f in Directory(
      'ios/Runner/Assets.xcassets/AppIcon.appiconset',
    ).listSync().whereType<File>()) {
      if (!f.path.endsWith('.png')) continue;
      final name = f.uri.pathSegments.last;
      final match = RegExp(r'AppIcon-([0-9.]+)x[0-9.]+@(\d)x').firstMatch(name);
      if (match != null) {
        write(f.path, (double.parse(match[1]!) * int.parse(match[2]!)).round());
      }
    }
  });
}
