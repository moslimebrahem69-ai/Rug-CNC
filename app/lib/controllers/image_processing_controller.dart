import 'dart:typed_data';

import '../models/image_info.dart';
import '../models/image_processing_settings.dart';
import '../services/image_processing_service.dart';

class ImageProcessingController {
  Uint8List? originalImage;
  Uint8List? processedImage;

  ImageInfoModel? imageInfo;

  final ImageProcessingSettings settings =
      ImageProcessingSettings();

  bool analyzing = false;
  bool analyzed = false;

  int colors = 0;
  int stitches = 0;
  double threadLength = 0;
  double estimatedTime = 0;

  int width = 0;
  int height = 0;

  void setImage(
    Uint8List bytes,
    ImageInfoModel info,
  ) {
    originalImage = bytes;
    processedImage = bytes;
    imageInfo = info;

    width = info.width;
    height = info.height;

    settings.reset();

    analyzed = false;
  }

  Future<void> analyze() async {
    if (originalImage == null) return;

    analyzing = true;

    final result =
        await ImageProcessingService.analyze(originalImage!);

    colors = result.colors;
    stitches = result.stitches;
    threadLength = result.threadLength;
    estimatedTime = result.estimatedTime;

    analyzing = false;
    analyzed = true;
  }

 void applyProcessing() {
  if (originalImage == null) return;

  Uint8List current = originalImage!;

  // Brightness
  current = ImageProcessingService.adjustBrightness(
    current,
    settings.brightness,
  );

  // Contrast
  current = ImageProcessingService.adjustContrast(
    current,
    settings.contrast,
  );

  // Saturation
  current = ImageProcessingService.adjustSaturation(
    current,
    settings.saturation,
  );

  // Blur
  if (settings.blur > 0) {
    current = ImageProcessingService.blurImage(
      current,
      settings.blur,
    );
  }

  // Sharpen
  if (settings.sharpen > 0) {
    current = ImageProcessingService.sharpenImage(
      current,
      settings.sharpen,
    );
  }

  processedImage = current;
}

void updateBrightness(double value) {
  settings.brightness = value;
  applyProcessing();
}

void updateContrast(double value) {
  settings.contrast = value;
  applyProcessing();
}

  void reset() {
    settings.reset();

    if (originalImage != null) {
      processedImage = originalImage;
    }

    analyzed = false;
  }
 void updateSaturation(double value) {
  settings.saturation = value;
  applyProcessing();
}

void updateBlur(double value) {
  settings.blur = value;
  applyProcessing();
}

void updateSharpen(double value) {
  settings.sharpen = value;
  applyProcessing();
}
  //================ Properties =================//

  double get brightness => settings.brightness;
  double get contrast => settings.contrast;
  double get saturation => settings.saturation;
  double get blur => settings.blur;
  double get sharpen => settings.sharpen;

  set brightness(double v) => settings.brightness = v;
  set contrast(double v) => settings.contrast = v;
  set saturation(double v) => settings.saturation = v;
  set blur(double v) => settings.blur = v;
  set sharpen(double v) => settings.sharpen = v;
}
