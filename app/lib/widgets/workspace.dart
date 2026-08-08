import 'dart:typed_data';

import 'package:flutter/material.dart';

class Workspace extends StatelessWidget {
  final Uint8List? imageBytes;

  const Workspace({
    super.key,
    this.imageBytes,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xff0B1120),
      child: Stack(
        children: [
          CustomPaint(
            size: Size.infinite,
            painter: GridPainter(),
          ),

          Center(
            child: Container(
              width: 700,
              height: 700,
              decoration: BoxDecoration(
                color: const Color(0xff182233),
                borderRadius: BorderRadius.circular(18),
               border: Border.all(
  color: Colors.blue.withValues(alpha: 0.4),
),
              ),
              child: imageBytes == null
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.add_photo_alternate_outlined,
                            size: 80,
                            color: Colors.white30,
                          ),
                          SizedBox(height: 20),
                          Text(
                            "Import Image",
                            style: TextStyle(
                              fontSize: 24,
                              color: Colors.white54,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: InteractiveViewer(
                        minScale: 0.2,
                        maxScale: 15,
                        child: Image.memory(
                          imageBytes!,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const double space = 25;

    final small = Paint()
      ..color = const Color(0xff1B2535)
      ..strokeWidth = 1;

    final big = Paint()
      ..color = const Color(0xff263549)
      ..strokeWidth = 1.5;

    for (double x = 0; x <= size.width; x += space) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        x % (space * 4) == 0 ? big : small,
      );
    }

    for (double y = 0; y <= size.height; y += space) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        y % (space * 4) == 0 ? big : small,
      );
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}