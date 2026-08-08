import 'dart:typed_data';
import 'package:image/image.dart' as img;

import '../models/image_analysis.dart';

class ImageProcessingService {
  //================ Analyze =================//

  static Future<ImageAnalysis> analyze(
    Uint8List bytes,
  ) async {
    final image = img.decodeImage(bytes);

    if (image == null) {
      throw Exception("Unable to decode image");
    }

    final stitches = (image.width * image.height) ~/ 3;
    final threadLength = stitches * 0.003;
    final estimatedTime = stitches / 450;

    return ImageAnalysis(
      colors: 32,
      width: image.width,
      height: image.height,
      stitches: stitches,
      threadLength: threadLength,
      estimatedTime: estimatedTime,
    );
  }

  //================ Brightness =================//

  static Uint8List adjustBrightness(
    Uint8List bytes,
    double value,
  ) {
    final image = img.decodeImage(bytes);

    if (image == null) return bytes;

    final copy = img.Image.from(image);

    img.adjustColor(
      copy,
      brightness: value / 100,
    );

    return Uint8List.fromList(
      img.encodePng(copy),
    );
  }

  //================ Contrast =================//

  static Uint8List adjustContrast(
    Uint8List bytes,
    double value,
  ) {
    final image = img.decodeImage(bytes);

    if (image == null) return bytes;

    final copy = img.Image.from(image);

    img.adjustColor(
      copy,
      contrast: value,
    );

    return Uint8List.fromList(
      img.encodePng(copy),
    );
  }

  //================ Saturation =================//

  static Uint8List adjustSaturation(
    Uint8List bytes,
    double value,
  ) {
    final image = img.decodeImage(bytes);

    if (image == null) return bytes;

    final copy = img.Image.from(image);

    img.adjustColor(
      copy,
      saturation: value,
    );

    return Uint8List.fromList(
      img.encodePng(copy),
    );
  }

  //================ Blur =================//

  static Uint8List blurImage(
    Uint8List bytes,
    double value,
  ) {
    final image = img.decodeImage(bytes);

    if (image == null) return bytes;

    final copy = img.Image.from(image);

    img.gaussianBlur(
      copy,
      radius: value.round(),
    );

    return Uint8List.fromList(
      img.encodePng(copy),
    );
  }

  //================ Sharpen =================//

  static Uint8List sharpenImage(
    Uint8List bytes,
    double value,
  ) {
    final image = img.decodeImage(bytes);

    if (image == null) return bytes;

    final copy = img.Image.from(image);

    img.convolution(
      copy,
      filter: [
        0, -1, 0,
        -1, 5 + value, -1,
        0, -1, 0,
      ],
    );

    return Uint8List.fromList(
      img.encodePng(copy),
    );
  }
}