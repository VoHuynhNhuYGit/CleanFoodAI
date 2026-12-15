import 'dart:js_interop';
import 'dart:typed_data';
import 'dart:convert';

@JS('cleanfoodClassify')
external JSPromise<JSString> predict(JSUint8Array bytes);
Future<List<double>> classify(Uint8List jpeg) async {
  final result = (await predict(jpeg.toJS).toDart).toDart;
  return (jsonDecode(result) as List)
      .map((n) => (n as num).toDouble())
      .toList();
}
