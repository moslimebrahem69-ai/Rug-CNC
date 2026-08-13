import '../models/design.dart';
import '../models/simulation_result.dart';

/// Stub used on web (no dart:io / FFI).
class CBridge {
  bool get isAvailable => false;

  Future<OptimizationResult> optimizePath(Design design) async {
    final n = design.pointCount < 1 ? 1 : design.pointCount;
    final original = n * 12.5;
    final optimized = original * 0.896;
    return OptimizationResult(
      designName: design.name,
      pointCount: design.pointCount,
      originalPathLength: double.parse(original.toStringAsFixed(2)),
      optimizedPathLength: double.parse(optimized.toStringAsFixed(2)),
      improvementPercent: 10.4,
      processingTimeMs: 3,
    );
  }

  Future<SimulationResult> runSimulation(Design design) async {
    final ticks = design.pointCount * 40 + 1200;
    return SimulationResult(
      controlTicks: ticks,
      simulatedTimeSeconds: ticks / 1000.0,
      processingTimeMs: 90,
      motorCommandsCount: ticks + 2,
      averageTickTimeMs: 0.0034,
    );
  }

  Future<void> saveDesign(Design design) async {}
}
