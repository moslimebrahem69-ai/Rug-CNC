import 'package:flutter/material.dart';

import '../../controllers/image_processing_controller.dart';

class PropertiesPanel extends StatelessWidget {
  final ImageProcessingController controller;
  final VoidCallback onAnalyze;

  const PropertiesPanel({
    super.key,
    required this.controller,
    required this.onAnalyze,
  });

  Widget infoTile(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white54,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320,
      decoration: const BoxDecoration(
        color: Color(0xff111827),
        border: Border(
          left: BorderSide(
            color: Color(0xff374151),
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text(
                "Properties",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 25),

            if (controller.imageInfo == null)
              const Expanded(
                child: Center(
                  child: Text(
                    "No Image Loaded",
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 18,
                    ),
                  ),
                ),
              )
            else
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Image Information",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 15),

                      infoTile(
                        "Name",
                        controller.imageInfo!.name,
                      ),

                      infoTile(
                        "Size",
                        "${controller.imageInfo!.sizeMB.toStringAsFixed(2)} MB",
                      ),

                      infoTile(
                        "Width",
                        "${controller.width} px",
                      ),

                      infoTile(
                        "Height",
                        "${controller.height} px",
                      ),

                      const SizedBox(height: 25),

                      const Divider(),

                      const SizedBox(height: 25),

                      const Text(
                        "Image Analysis",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 15),

                      infoTile(
                        "Colors",
                        controller.analyzed
                            ? controller.colors.toString()
                            : "--",
                      ),

                      infoTile(
                        "Stitches",
                        controller.analyzed
                            ? controller.stitches.toString()
                            : "--",
                      ),

                      infoTile(
                        "Thread",
                        controller.analyzed
                            ? "${controller.threadLength.toStringAsFixed(2)} m"
                            : "--",
                      ),

                      infoTile(
                        "Time",
                        controller.analyzed
                            ? "${controller.estimatedTime.toStringAsFixed(1)} min"
                            : "--",
                      ),

                      const SizedBox(height: 30),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: controller.analyzing
                              ? null
                              : onAnalyze,
                          icon: controller.analyzing
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.analytics),
                          label: Text(
                            controller.analyzing
                                ? "Analyzing..."
                                : "Analyze Image",
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}