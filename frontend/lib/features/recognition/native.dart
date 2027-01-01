import 'dart:typed_data';
import 'dart:isolate';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'pixels.dart';

Future<List<double>> classify(Uint8List model, Uint8List jpeg) =>
    Isolate.run(() => infer(model, jpeg));

List<double> infer(Uint8List model, Uint8List jpeg) {
  final runner = Interpreter.fromBuffer(model);
  try {
    final input = runner.getInputTensor(0), out = runner.getOutputTensor(0);
    if (input.shape.join(',') != '1,224,224,3' ||
        input.type != TensorType.float32 ||
        out.type != TensorType.float32 ||
        out.shape.join(',') != '1,103') {
      throw StateError('Tensor');
    }
    final rgb = modelPixels(jpeg);
    final values = Float32List(rgb.length);
    for (var i = 0; i < rgb.length; i++) {
      values[i] = rgb[i].toDouble();
    }
    input.data = values.buffer.asUint8List();
    runner.invoke();
    return Float32List.fromList(Float32List.sublistView(out.data));
  } finally {
    runner.close();
  }
}
