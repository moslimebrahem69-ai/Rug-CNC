import 'dart:math' as math;

import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/studio_service.dart';
import '../theme/studio_colors.dart';

class StudioCanvas extends StatefulWidget {
  final VoidCallback onPickImage;

  const StudioCanvas({super.key, required this.onPickImage});

  @override
  State<StudioCanvas> createState() => _StudioCanvasState();
}

class _StudioCanvasState extends State<StudioCanvas> {
  bool _dragging = false;

  @override
  Widget build(BuildContext context) {
    final service = context.watch<StudioService>();

    return DropTarget(
      onDragEntered: (_) => setState(() => _dragging = true),
      onDragExited: (_) => setState(() => _dragging = false),
      onDragDone: (detail) async {
        setState(() => _dragging = false);
        if (detail.files.isEmpty) return;
        final file = detail.files.first;
        final name = file.name;
        final lower = name.toLowerCase();
        if (!(lower.endsWith('.png') ||
            lower.endsWith('.jpg') ||
            lower.endsWith('.jpeg') ||
            lower.endsWith('.webp') ||
            lower.endsWith('.gif') ||
            lower.endsWith('.bmp'))) {
          return;
        }
        final bytes = await file.readAsBytes();
        await service.loadImageBytes(bytes, name);
      },
      child: MouseRegion(
        onHover: (event) {
          service.setCursor(event.localPosition.dx, event.localPosition.dy);
        },
        child: Container(
          color: StudioColors.bgCanvas,
          child: CustomPaint(
            painter: _GridPainter(zoom: service.zoom),
            child: Center(
              child: service.hasImage
                  ? _loadedImage(service)
                  : _dropZone(service),
            ),
          ),
        ),
      ),
    );
  }

  Widget _dropZone(StudioService service) {
    return GestureDetector(
      onTap: widget.onPickImage,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 420,
        height: 280,
        decoration: BoxDecoration(
          color: _dragging
              ? StudioColors.bgDropZone.withValues(alpha: 0.95)
              : StudioColors.bgDropZone,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _dragging ? StudioColors.accent : StudioColors.borderSoft,
            width: _dragging ? 2 : 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              size: 56,
              color: _dragging
                  ? StudioColors.accent
                  : StudioColors.textMuted.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 14),
            Text(
              'Drop Image Here',
              style: TextStyle(
                color: _dragging
                    ? StudioColors.textPrimary
                    : StudioColors.textSecondary,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'or click to browse',
              style: TextStyle(
                color: StudioColors.textMuted,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _loadedImage(StudioService service) {
    return Transform.scale(
      scale: service.zoom,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720, maxHeight: 520),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            alignment: Alignment.bottomLeft,
            children: [
              Image.memory(
                service.imageBytes!,
                fit: BoxFit.contain,
              ),
              _ImageMetaBinder(service: service),
              if (service.lastOptimization != null)
                Positioned(
                  left: 10,
                  bottom: 10,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'C path −${service.lastOptimization!.improvementPercent.toStringAsFixed(1)}%',
                      style: const TextStyle(
                        color: StudioColors.ready,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImageMetaBinder extends StatefulWidget {
  final StudioService service;
  const _ImageMetaBinder({required this.service});

  @override
  State<_ImageMetaBinder> createState() => _ImageMetaBinderState();
}

class _ImageMetaBinderState extends State<_ImageMetaBinder> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bytes = widget.service.imageBytes;
      if (bytes == null) return;
      final provider = MemoryImage(bytes);
      provider.resolve(const ImageConfiguration()).addListener(
        ImageStreamListener((info, _) {
          widget.service.setImageMeta(
            width: info.image.width,
            height: info.image.height,
          );
        }),
      );
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class _GridPainter extends CustomPainter {
  final double zoom;
  _GridPainter({required this.zoom});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF243041)
      ..strokeWidth = 1;

    final step = 28.0 * math.max(0.5, zoom);
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) =>
      oldDelegate.zoom != zoom;
}
