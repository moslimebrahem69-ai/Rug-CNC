import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/design.dart';
import '../services/machine_service.dart';
import '../theme/hmi_colors.dart';

class PathPreview extends StatelessWidget {
  const PathPreview({super.key});

  @override
  Widget build(BuildContext context) {
    final svc = context.watch<MachineService>();
    final pts = svc.programPoints;
    final s = svc.status;

    return Container(
      color: HmiColors.bg,
      child: CustomPaint(
        painter: _PathPainter(
          points: pts,
          headX: s.x,
          headY: s.y,
          progressIndex: s.pathIndex,
        ),
        child: pts.isEmpty
            ? const Center(
                child: Text(
                  'No program loaded\nOpen DESIGN → Optimize → Load to AUTO',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: HmiColors.textMute, fontSize: 13),
                ),
              )
            : Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text(
                    svc.loadedProgramName ?? 'PROGRAM',
                    style: const TextStyle(
                        color: HmiColors.textDim, fontSize: 12),
                  ),
                ),
              ),
      ),
    );
  }
}

class _PathPainter extends CustomPainter {
  final List<TuftPoint> points;
  final double headX;
  final double headY;
  final int progressIndex;

  _PathPainter({
    required this.points,
    required this.headX,
    required this.headY,
    required this.progressIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // grid
    final grid = Paint()
      ..color = const Color(0xFF1A2740)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 40) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 0; y < size.height; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    if (points.isEmpty) return;

    double minX = points.first.x, maxX = points.first.x;
    double minY = points.first.y, maxY = points.first.y;
    for (final p in points) {
      if (p.x < minX) minX = p.x;
      if (p.x > maxX) maxX = p.x;
      if (p.y < minY) minY = p.y;
      if (p.y > maxY) maxY = p.y;
    }
    final spanX = (maxX - minX).abs() < 1 ? 1.0 : (maxX - minX);
    final spanY = (maxY - minY).abs() < 1 ? 1.0 : (maxY - minY);
    const pad = 40.0;

    Offset map(double x, double y) {
      final nx = pad + (x - minX) / spanX * (size.width - 2 * pad);
      final ny = size.height - pad - (y - minY) / spanY * (size.height - 2 * pad);
      return Offset(nx, ny);
    }

    final done = Paint()
      ..color = HmiColors.modeActive
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final todo = Paint()
      ..color = HmiColors.accent.withValues(alpha: 0.45)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    for (var i = 0; i < points.length - 1; i++) {
      final a = map(points[i].x, points[i].y);
      final b = map(points[i + 1].x, points[i + 1].y);
      canvas.drawLine(a, b, i < progressIndex ? done : todo);
    }

    final head = map(headX, headY);
    canvas.drawCircle(
        head,
        7,
        Paint()
          ..color = HmiColors.alarm
          ..style = PaintingStyle.fill);
    canvas.drawCircle(
        head,
        10,
        Paint()
          ..color = HmiColors.warn
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(covariant _PathPainter old) =>
      old.points != points ||
      old.headX != headX ||
      old.headY != headY ||
      old.progressIndex != progressIndex;
}
