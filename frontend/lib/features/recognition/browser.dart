import 'pixels.dart';
import 'dart:js_interop';
import 'dart:typed_data';
import 'dart:convert';

@JS('cleanfoodClassify')
external JSPromise<JSString> predict(JSUint8Array model, JSUint8Array bytes);
Future<List<double>> classify(Uint8List model, Uint8List jpeg) async {
  final result = (await predict(
    model.toJS,
    modelPixels(jpeg).toJS,
  ).toDart).toDart;
  return (jsonDecode(result) as List)
      .map((n) => (n as num).toDouble())
      .toList();
}
