import 'dart:convert';
import 'package:cleanfoodai/features/recognition/service.dart';
import 'package:cleanfoodai/features/recognition/pixels.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('CleanFood 103 assets and zero-based predictions', () async {
    final (_, labels, map) = await loadClassifierAssets();
    final indexed = jsonDecode(
      await rootBundle.loadString('assets/models/labels.json'),
    );
    for (var i = 0; i < labels.length; i++) {
      expect(labels[i], indexed['$i']);
    }
    final scores = List<double>.filled(103, 0)
      ..[0] = .6
      ..[102] = .4;
    final top = ranked(scores, labels, map, []);
    expect(top.first.name, 'baba nau chuoi dau');
    expect(top.last.name, 'xoi xeo');
  });
  test('Center crop preserves unscaled RGB channels', () {
    final image = img.Image(width: 300, height: 100);
    img.fillRect(
      image,
      x1: 100,
      y1: 0,
      x2: 199,
      y2: 99,
      color: img.ColorRgb8(220, 80, 25),
    );
    final pixels = modelPixels(img.encodeJpg(image, quality: 100));
    expect(pixels.length, 224 * 224 * 3);
    for (final i in [30, pixels.length - 33]) {
      expect(pixels[i], closeTo(220, 5));
      expect(pixels[i + 1], closeTo(80, 5));
      expect(pixels[i + 2], closeTo(25, 5));
    }
  });
}
