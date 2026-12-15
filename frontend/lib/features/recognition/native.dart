import 'package:flutter/services.dart';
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
      '03dd6d9129501f97be00775d9e17b5d9ad13be730149352adb8f4ca953b7a650') {
    throw StateError('Model');
  }
  final runner = Interpreter.fromBuffer(model);
  try {
    final input = runner.getInputTensor(0), out = runner.getOutputTensor(0);
    if (input.shape.join(',') != '1,192,192,3' ||
        input.type != TensorType.uint8 ||
        out.type != TensorType.uint8 ||
        out.shape.join(',') != '1,2024') {
      throw StateError('Tensor');
    }
    final image = img.copyResize(
      img.decodeJpg(jpeg)!,
      width: 192,
      height: 192,
      interpolation: img.Interpolation.linear,
    );
    input.data = image.getBytes(order: img.ChannelOrder.rgb);
    runner.invoke();
    return out.data.map((v) => v / 256).toList();
  } finally {
    runner.close();
  }
}
