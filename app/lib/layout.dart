
import 'dart:typed_data';
import 'package:flutter/material.dart';

import 'controllers/image_processing_controller.dart';
import 'services/image_service.dart';

import 'widgets/top_bar.dart';
import 'widgets/workspace.dart';
import 'widgets/image_processing/image_processing_panel.dart';

class AppLayout extends StatefulWidget {
  const AppLayout({super.key});

  @override
  State<AppLayout> createState() => _AppLayoutState();
}

class _AppLayoutState extends State<AppLayout> {
  final ImageProcessingController controller =
      ImageProcessingController();

 Future<void> importImage() async {
  try {
    final result = await ImageService.pickImage();

    if (result == null) return;

    controller.setImage(
      result["bytes"] as Uint8List,
      result["info"],
    );

    if (!mounted) return;

    setState(() {});
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Failed to import image: $e"),
      ),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          //================ Sidebar =================//

          Container(
            width: 90,
            color: const Color(0xff111827),
            child: Column(
              children: [
                const SizedBox(height: 20),

                Container(
                  width: 55,
                  height: 55,
                  decoration: BoxDecoration(
                    color: const Color(0xff2563EB),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.auto_awesome,
                    color: Colors.white,
                    size: 30,
                  ),
                ),

                const SizedBox(height: 35),

                _tool(Icons.dashboard_outlined, true),

                _tool(
                  Icons.image_outlined,
                  false,
                  onTap: importImage,
                ),

                _tool(Icons.crop_outlined, false),
                _tool(Icons.palette_outlined, false),
                _tool(Icons.route_outlined, false),
                _tool(Icons.animation_outlined, false),
                _tool(Icons.precision_manufacturing_outlined, false),

                const Spacer(),

                _tool(Icons.settings_outlined, false),

                const SizedBox(height: 20),
              ],
            ),
          ),

          //================ CENTER =================//

          Expanded(
            child: Column(
              children: [
                const TopBar(),

                Expanded(
                  child: Workspace(
                    imageBytes: controller.processedImage,
                  ),
                ),

                Container(
                  height: 36,
                  color: const Color(0xff111827),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.circle,
                        color: Colors.green,
                        size: 10,
                      ),
                      SizedBox(width: 8),
                      Text("Ready"),
                      Spacer(),
                      Text("X : 0"),
                      SizedBox(width: 20),
                      Text("Y : 0"),
                      SizedBox(width: 30),
                      Text("Zoom : 100%"),
                    ],
                  ),
                ),
              ],
            ),
          ),
                    //================ RIGHT PANEL =================//

          ImageProcessingPanel(
            brightness: controller.settings.brightness,
            contrast: controller.settings.contrast,
            saturation: controller.settings.saturation,
            blur: controller.settings.blur,
            sharpen: controller.settings.sharpen,

            onBrightnessChanged: (v) {
              setState(() {
                controller.updateBrightness(v);
              });
            },

            onContrastChanged: (v) {
  setState(() {
    controller.updateContrast(v);
  });
},

            onSaturationChanged: (v) {
              setState(() {
                controller.updateSaturation(v);
              });
            },

            onBlurChanged: (v) {
              setState(() {
                controller.updateBlur(v);
              });
            },

            onSharpenChanged: (v) {
              setState(() {
                controller.updateSharpen(v);
              });
            },

            onReduceColors: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Reduce Colors - Coming Soon"),
                ),
              );
            },

            onRemoveBackground: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Remove Background - Coming Soon"),
                ),
              );
            },

            onReset: () {
              setState(() {
                controller.reset();
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _tool(
    IconData icon,
    bool active, {
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: active
                ? const Color(0xff2563EB)
                : const Color(0xff1F2937),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 28,
          ),
        ),
      ),
    );
  }
}