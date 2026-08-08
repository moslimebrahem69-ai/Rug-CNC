class ImageProcessingSettings {
  double brightness;
  double contrast;
  double saturation;
  double blur;
  double sharpen;

  int colors;

  bool removeBackground;

  ImageProcessingSettings({
    this.brightness = 0,
    this.contrast = 1,
    this.saturation = 1,
    this.blur = 0,
    this.sharpen = 0,
    this.colors = 32,
    this.removeBackground = false,
  });

  void reset() {
    brightness = 0;
    contrast = 1;
    saturation = 1;
    blur = 0;
    sharpen = 0;
    colors = 32;
    removeBackground = false;
  }
}