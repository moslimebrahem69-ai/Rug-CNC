import '../models/design.dart';
import '../models/simulation_result.dart';

import 'c_bridge_stub.dart'
    if (dart.library.io) 'c_bridge_io.dart' as impl;

/// Public entry: picks IO (C FFI) or web stub automatically.
class CBridge {
  final impl.CBridge _inner = impl.CBridge();

  bool get isAvailable => _inner.isAvailable;

  Future<OptimizationResult> optimizePath(Design design) =>
      _inner.optimizePath(design);

  Future<SimulationResult> runSimulation(Design design) =>
      _inner.runSimulation(design);

  Future<void> saveDesign(Design design) => _inner.saveDesign(design);
}
