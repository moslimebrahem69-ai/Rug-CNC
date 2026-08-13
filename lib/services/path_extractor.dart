import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../models/design.dart';

/// Extracts an ordered motion path from a design bitmap.
/// Tuned for speed: aggressive downscale + capped point count.
class PathExtractor {
  static List<TuftPoint> extractFromBytes(
    Uint8List bytes, {
    double workWidthMm = 600,
    double workHeightMm = 400,
    double pitchMm = 10,
    int darkThreshold = 140,
    int maxPoints = 220,
  }) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return [];

    // Smaller decode = much lighter on UI isolate
    const maxSide = 280;
    img.Image src = decoded;
    if (src.width > maxSide || src.height > maxSide) {
      src = img.copyResize(
        src,
        width: src.width >= src.height ? maxSide : null,
        height: src.height > src.width ? maxSide : null,
        interpolation: img.Interpolation.average,
      );
    }

    final gray = img.grayscale(src);
    final w = gray.width;
    final h = gray.height;

    var sum = 0;
    var count = 0;
    for (var y = 0; y < h; y += 3) {
      for (var x = 0; x < w; x += 3) {
        sum += gray.getPixel(x, y).r.toInt();
        count++;
      }
    }
    final mean = count == 0 ? 128 : sum ~/ count;
    final thr = math.min(darkThreshold, mean - 8).clamp(40, 200);

    var cellX = math.max(3, (pitchMm / workWidthMm * w).round());
    var cellY = math.max(3, (pitchMm / workHeightMm * h).round());

    final raw = <TuftPoint>[];
    for (var cy = 0; cy < h; cy += cellY) {
      for (var cx = 0; cx < w; cx += cellX) {
        var dark = 0;
        var samples = 0;
        var accX = 0.0, accY = 0.0;
        final xEnd = math.min(w, cx + cellX);
        final yEnd = math.min(h, cy + cellY);
        // subsample inside cell
        for (var y = cy; y < yEnd; y += 2) {
          for (var x = cx; x < xEnd; x += 2) {
            samples++;
            final lum = gray.getPixel(x, y).r.toInt();
            if (lum <= thr) {
              dark++;
              accX += x;
              accY += y;
            }
          }
        }
        if (samples == 0) continue;
        if (dark / samples >= 0.2) {
          final px = accX / dark;
          final py = accY / dark;
          final mmX = px / (w - 1) * workWidthMm;
          final mmY = (1.0 - py / (h - 1)) * workHeightMm;
          raw.add(TuftPoint(x: mmX, y: mmY));
        }
      }
    }

    if (raw.isEmpty) return raw;
    var ordered = _nearestNeighborOrder(raw);
    if (ordered.length > maxPoints) {
      ordered = _decimate(ordered, maxPoints);
    }
    return ordered;
  }

  static List<TuftPoint> _decimate(List<TuftPoint> pts, int maxPoints) {
    if (pts.length <= maxPoints) return pts;
    final step = pts.length / maxPoints;
    final out = <TuftPoint>[];
    for (var i = 0; i < maxPoints; i++) {
      out.add(pts[(i * step).floor().clamp(0, pts.length - 1)]);
    }
    return out;
  }

  static List<TuftPoint> _nearestNeighborOrder(List<TuftPoint> input) {
    final left = List<TuftPoint>.from(input);
    left.sort((a, b) {
      final c = a.y.compareTo(b.y);
      return c != 0 ? -c : a.x.compareTo(b.x);
    });
    final out = <TuftPoint>[left.removeAt(0)];
    while (left.isNotEmpty) {
      var best = 0;
      var bestD = double.infinity;
      final last = out.last;
      for (var i = 0; i < left.length; i++) {
        final dx = left[i].x - last.x;
        final dy = left[i].y - last.y;
        final d = dx * dx + dy * dy;
        if (d < bestD) {
          bestD = d;
          best = i;
        }
      }
      out.add(left.removeAt(best));
    }
    return out;
  }

  /// Compact G-code (lighter than per-stitch M8/M9 spam).
  static String toGCode(
    List<TuftPoint> points, {
    double feedMmMin = 3000,
    double safeZ = 5,
    double stitchZ = 0,
    bool embroidery = true,
  }) {
    final b = StringBuffer();
    b.writeln('; RugCNC path — ${points.length} pts');
    b.writeln('G21');
    b.writeln('G90');
    b.writeln('G0 Z${safeZ.toStringAsFixed(2)}');
    if (points.isEmpty) {
      b.writeln('M2');
      return b.toString();
    }
    b.writeln(
        'G0 X${points.first.x.toStringAsFixed(2)} Y${points.first.y.toStringAsFixed(2)}');
    if (embroidery) b.writeln('M8 ; needle engage');
    for (final p in points) {
      b.writeln(
          'G1 X${p.x.toStringAsFixed(2)} Y${p.y.toStringAsFixed(2)} F${feedMmMin.toStringAsFixed(0)}');
    }
    if (embroidery) {
      b.writeln('M9 ; needle up');
      b.writeln('G0 Z${safeZ.toStringAsFixed(2)}');
    }
    b.writeln('M2');
    return b.toString();
  }
}
