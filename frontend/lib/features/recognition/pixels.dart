import 'dart:typed_data';
import 'dart:math';
import 'package:image/image.dart' as img;

// prepare() has already applied EXIF orientation and stripped metadata.
Uint8List modelPixels(Uint8List jpeg) {
  final image = img.decodeJpg(jpeg)!;
  final side = min(image.width, image.height);
  final square = img.copyCrop(
    image,
    x: (image.width - side) ~/ 2,
    y: (image.height - side) ~/ 2,
    width: side,
    height: side,
  );
  return img
      .copyResize(
        square,
        width: 224,
        height: 224,
        interpolation: img.Interpolation.linear,
      )
      .getBytes(order: img.ChannelOrder.rgb);
}
