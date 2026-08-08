class ImageAnalysis {
  final int colors;
  final int width;
  final int height;
  final int stitches;
  final double threadLength;
  final double estimatedTime;

  const ImageAnalysis({
    required this.colors,
    required this.width,
    required this.height,
    required this.stitches,
    required this.threadLength,
    required this.estimatedTime,
  });
}