import 'package:flutter/material.dart';

class ImageProcessingPanel extends StatelessWidget {
  final double brightness;
  final double contrast;
  final double saturation;
  final double blur;
  final double sharpen;

  final ValueChanged<double> onBrightnessChanged;
  final ValueChanged<double> onContrastChanged;
  final ValueChanged<double> onSaturationChanged;
  final ValueChanged<double> onBlurChanged;
  final ValueChanged<double> onSharpenChanged;

  final VoidCallback onReduceColors;
  final VoidCallback onRemoveBackground;
  final VoidCallback onReset;

  const ImageProcessingPanel({
    super.key,
    required this.brightness,
    required this.contrast,
    required this.saturation,
    required this.blur,
    required this.sharpen,
    required this.onBrightnessChanged,
    required this.onContrastChanged,
    required this.onSaturationChanged,
    required this.onBlurChanged,
    required this.onSharpenChanged,
    required this.onReduceColors,
    required this.onRemoveBackground,
    required this.onReset,
  });

  Widget buildSlider(
    String title,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          onChanged: onChanged,
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Image Processing",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 25),

          buildSlider(
            "Brightness",
            brightness,
            -100,
            100,
            onBrightnessChanged,
          ),

          buildSlider(
            "Contrast",
            contrast,
            0,
            3,
            onContrastChanged,
          ),

          buildSlider(
            "Saturation",
            saturation,
            0,
            3,
            onSaturationChanged,
          ),

          buildSlider(
            "Blur",
            blur,
            0,
            10,
            onBlurChanged,
          ),

          buildSlider(
            "Sharpen",
            sharpen,
            0,
            10,
            onSharpenChanged,
          ),

          const SizedBox(height: 15),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onReduceColors,
              child: const Text("Reduce Colors"),
            ),
          ),

          const SizedBox(height: 10),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onRemoveBackground,
              child: const Text("Remove Background"),
            ),
          ),

          const SizedBox(height: 10),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: onReset,
              child: const Text("Reset"),
            ),
          ),
        ],
      ),
    );
  }
}