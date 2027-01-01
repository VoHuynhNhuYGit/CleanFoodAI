import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:cleanfood_database/cleanfood_database.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import '../../domain/models.dart';
import 'native.dart' if (dart.library.js_interop) 'browser.dart';

const modelVersion = 'CleanFood 103/a2662221';
Uint8List prepare((Uint8List, int, bool) request) {
  final (bytes, turns, crop) = request;
  if (bytes.length > 12 * 1024 * 1024) {
    throw const Problem('Chọn ảnh dưới 12 MB.');
  }
  final decoder = img.findDecoderForData(bytes);
  final info = decoder?.startDecode(bytes);
  if (info == null ||
      info.width * info.height > 24000000 ||
      info.width < 32 ||
      info.height < 32) {
    throw const Problem('Ảnh hỏng hoặc kích thước không hỗ trợ.');
  }
  final decoded = decoder!.decodeFrame(0);
  if (decoded == null) throw const Problem('Không đọc được ảnh.');
  var image = img.bakeOrientation(decoded);
  if (turns != 0) image = img.copyRotate(image, angle: 90 * turns);
  final size = image.width > image.height ? image.width : image.height;
  if (size > 1280) {
    image = img.copyResize(
      image,
      width: image.width == size ? 1280 : null,
      height: image.height == size ? 1280 : null,
    );
  }
  if (crop) {
    image = img.copyResizeCropSquare(
      image,
      size: image.width < image.height ? image.width : image.height,
    );
  }
  // Drop metadata and any GPS coordinates before retaining an image.
  final rgb = image.convert(numChannels: 3);
  return img.encodeJpg(
    img.Image.fromBytes(
      width: rgb.width,
      height: rgb.height,
      bytes: rgb.getBytes().buffer,
      numChannels: 3,
    ),
    quality: 88,
  );
}

abstract interface class RecognitionService {
  Future<List<Prediction>> recognize(Uint8List jpeg, List<Food> catalog);
}

List<Prediction> ranked(
  List<double> scores,
  List<String> labels,
  Json map,
  List<Food> catalog,
) {
  if (scores.length != labels.length ||
      scores.any((s) => !s.isFinite || s < 0 || s > 1)) {
    throw const Problem('Model và danh sách nhãn chưa khớp.');
  }
  final ids = List.generate(scores.length, (i) => i)
    ..sort((a, b) => scores[b].compareTo(scores[a]));
  final result = <Prediction>[];
  for (final id in ids.where((i) => scores[i] > 0).take(3)) {
    final label = labels[id].trim();
    final f = catalog
        .where(
          (x) =>
              x.id ==
              map[label == 'ca-ri-ga' ? 'chicken curry' : label.toLowerCase()],
        )
        .firstOrNull;
    result.add(
      Prediction(f?.name ?? label.replaceAll('-', ' '), scores[id], f?.id),
    );
  }
  return result;
}

Future<(Uint8List, List<String>, Json)> loadClassifierAssets() async {
  final data = await rootBundle.load('assets/models/cleanfood.tflite');
  final model = Uint8List.sublistView(data);
  final labels = const LineSplitter().convert(
    await rootBundle.loadString('assets/models/labels.txt'),
  );
  final meta = jsonDecode(
    await rootBundle.loadString('assets/models/model_metadata.json'),
  );
  if (meta['version'] != modelVersion ||
      labels.length != 103 ||
      sha256.convert(model).toString() != meta['sha256'] ||
      sha256.convert(utf8.encode(labels.join('\n'))).toString() !=
          meta['labels_sha256']) {
    throw const Problem('Model và danh sách nhãn chưa khớp.');
  }
  final Json map = jsonDecode(await rootBundle.loadString(mappingAsset));
  return (model, labels, map);
}

class DeviceRecognition implements RecognitionService {
  (Uint8List, List<String>, Json)? _assets;
  @override
  Future<List<Prediction>> recognize(Uint8List jpeg, List<Food> catalog) async {
    final (model, labels, map) = _assets ??= await loadClassifierAssets();
    final scores = await classify(model, jpeg);
    return ranked(scores, labels, map, catalog);
  }
}

Uint8List thumbnail(Uint8List bytes) => img.encodeJpg(
  img.copyResizeCropSquare(img.decodeJpg(bytes)!, size: 240),
  quality: 80,
);
