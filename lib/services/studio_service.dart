import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/design.dart';
import '../models/simulation_result.dart';
import 'c_bridge.dart';

enum StudioTool {
  sparkles,
  grid,
  image,
  crop,
  palette,
  path,
  link,
}

class StudioService extends ChangeNotifier {
  final CBridge _cBridge = CBridge();

  StudioTool _activeTool = StudioTool.grid;
  bool _machineOnline = false;
  double _cursorX = 0;
  double _cursorY = 0;
  double _zoom = 1.0;
  String _statusMessage = 'Ready';

  Uint8List? _imageBytes;
  String? _imageName;
  int? _imageWidth;
  int? _imageHeight;

  Design? _selectedDesign;
  OptimizationResult? _lastOptimization;
  SimulationResult? _lastSimulation;
  bool _isOptimizing = false;
  bool _isSimulating = false;

  StudioTool get activeTool => _activeTool;
  bool get machineOnline => _machineOnline;
  double get cursorX => _cursorX;
  double get cursorY => _cursorY;
  double get zoom => _zoom;
  String get statusMessage => _statusMessage;
  Uint8List? get imageBytes => _imageBytes;
  String? get imageName => _imageName;
  int? get imageWidth => _imageWidth;
  int? get imageHeight => _imageHeight;
  bool get hasImage => _imageBytes != null;
  Design? get selectedDesign => _selectedDesign;
  OptimizationResult? get lastOptimization => _lastOptimization;
  SimulationResult? get lastSimulation => _lastSimulation;
  bool get isOptimizing => _isOptimizing;
  bool get isSimulating => _isSimulating;
  bool get cEngineReady => _cBridge.isAvailable;
  String get engineLabel => _cBridge.isAvailable ? 'C Engine' : 'C Mock';

  void setActiveTool(StudioTool tool) {
    _activeTool = tool;
    notifyListeners();
  }

  void setCursor(double x, double y) {
    _cursorX = x;
    _cursorY = y;
    notifyListeners();
  }

  void setZoom(double zoom) {
    _zoom = zoom.clamp(0.25, 4.0);
    notifyListeners();
  }

  void zoomIn() => setZoom(_zoom + 0.1);
  void zoomOut() => setZoom(_zoom - 0.1);

  void toggleMachine() {
    _machineOnline = !_machineOnline;
    _statusMessage = _machineOnline ? 'Machine Online' : 'Machine Offline';
    notifyListeners();
  }

  Future<void> loadImageBytes(Uint8List bytes, String name) async {
    _imageBytes = bytes;
    _imageName = name;
    _imageWidth = null;
    _imageHeight = null;
    _lastOptimization = null;
    _lastSimulation = null;

    _selectedDesign = Design(
      id: const Uuid().v4(),
      name: name,
      description: 'Imported image design',
      tufts: _samplePointsFromImage(bytes.length),
      imagePath: name,
    );

    _statusMessage = 'Image loaded: $name';
    _activeTool = StudioTool.image;
    notifyListeners();
  }

  void clearImage() {
    _imageBytes = null;
    _imageName = null;
    _imageWidth = null;
    _imageHeight = null;
    _selectedDesign = null;
    _lastOptimization = null;
    _lastSimulation = null;
    _statusMessage = 'Ready';
    notifyListeners();
  }

  void setImageMeta({int? width, int? height}) {
    _imageWidth = width;
    _imageHeight = height;
    if (_selectedDesign != null) {
      _selectedDesign = _selectedDesign!.copyWith(
        imageWidth: width,
        imageHeight: height,
      );
    }
    notifyListeners();
  }

  Future<void> optimizePath() async {
    if (_selectedDesign == null) {
      _statusMessage = 'Load an image first';
      notifyListeners();
      return;
    }

    _isOptimizing = true;
    _statusMessage = 'Optimizing path via C...';
    notifyListeners();

    try {
      _lastOptimization = await _cBridge.optimizePath(_selectedDesign!);
      _statusMessage =
          'Optimized: ${_lastOptimization!.improvementPercent.toStringAsFixed(1)}% shorter ($engineLabel)';
    } catch (e) {
      _statusMessage = 'Optimization failed: $e';
    }

    _isOptimizing = false;
    notifyListeners();
  }

  Future<void> runSimulation() async {
    if (_selectedDesign == null) {
      _statusMessage = 'Load an image first';
      notifyListeners();
      return;
    }
    if (_lastOptimization == null) {
      _statusMessage = 'Run optimize first';
      notifyListeners();
      return;
    }

    _isSimulating = true;
    _statusMessage = 'Running C simulation...';
    notifyListeners();

    try {
      _lastSimulation = await _cBridge.runSimulation(_selectedDesign!);
      _statusMessage =
          'Sim done: ${_lastSimulation!.motorCommandsCount} cmds ($engineLabel)';
    } catch (e) {
      _statusMessage = 'Simulation failed: $e';
    }

    _isSimulating = false;
    notifyListeners();
  }

  List<TuftPoint> _samplePointsFromImage(int seed) {
    final rng = math.Random(seed);
    final points = <TuftPoint>[];
    for (var row = 0; row < 8; row++) {
      for (var col = 0; col < 12; col++) {
        if (rng.nextDouble() > 0.35) {
          points.add(TuftPoint(
            x: 40 + col * 35.0 + rng.nextDouble() * 4,
            y: 40 + row * 28.0 + rng.nextDouble() * 4,
          ));
        }
      }
    }
    return points;
  }
}
