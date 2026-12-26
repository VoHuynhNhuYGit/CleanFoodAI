import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:crypto/crypto.dart';
import 'dart:isolate';

Future<List<double>> classify(Uint8List jpeg) async {
  final model = (await rootBundle.load(
    'assets/models/food_model.tflite',
  )).buffer.asUint8List();
  return Isolate.run(() => infer(model, jpeg));
}

List<double> infer(Uint8List model, Uint8List jpeg) {
  if (sha256.convert(model).toString() !=
      'a26622214cfdfdd5d3213513f798eacff9692777e7824857fff9b63df3f161ce') {
    throw StateError('Model');
  }
  final runner = Interpreter.fromBuffer(model);
  try {
    final input = runner.getInputTensor(0), out = runner.getOutputTensor(0);
    if (input.shape.join(',') != '1,224,224,3' ||
        input.type != TensorType.float32 ||
        out.type != TensorType.float32 ||
        out.shape.join(',') != '1,103') {
      throw StateError('Tensor');
    }
    final decoded = img.decodeJpg(jpeg)!;
    final side = decoded.width < decoded.height
        ? decoded.width
        : decoded.height;
    final square = img.copyCrop(
      decoded,
      x: (decoded.width - side) ~/ 2,
      y: (decoded.height - side) ~/ 2,
      width: side,
      height: side,
    );
    final image = img.copyResize(
      square,
      width: 224,
      height: 224,
      interpolation: img.Interpolation.linear,
    );
    final rgb = image.getBytes(order: img.ChannelOrder.rgb);
    final pixels = Float32List(rgb.length);
    for (var i = 0; i < rgb.length; i++) {
      pixels[i] = rgb[i].toDouble();
    }
    input.data = pixels.buffer.asUint8List();
    runner.invoke();
    final scores = Float32List(103);
    scores.buffer.asUint8List().setAll(0, out.data);
    return scores;
  } finally {
    runner.close();
  }
}
