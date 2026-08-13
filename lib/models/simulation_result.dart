class OptimizationResult {
  final String designName;
  final int pointCount;
  final double originalPathLength;
  final double optimizedPathLength;
  final double improvementPercent;
  final int processingTimeMs;

  const OptimizationResult({
    required this.designName,
    required this.pointCount,
    required this.originalPathLength,
    required this.optimizedPathLength,
    required this.improvementPercent,
    required this.processingTimeMs,
  });

  factory OptimizationResult.fromJson(Map<String, dynamic> json) =>
      OptimizationResult(
        designName: json['designName'] as String,
        pointCount: json['pointCount'] as int,
        originalPathLength: (json['originalPathLength'] as num).toDouble(),
        optimizedPathLength: (json['optimizedPathLength'] as num).toDouble(),
        improvementPercent: (json['improvementPercent'] as num).toDouble(),
        processingTimeMs: json['processingTimeMs'] as int,
      );

  Map<String, dynamic> toJson() => {
        'designName': designName,
        'pointCount': pointCount,
        'originalPathLength': originalPathLength,
        'optimizedPathLength': optimizedPathLength,
        'improvementPercent': improvementPercent,
        'processingTimeMs': processingTimeMs,
      };
}

class SimulationResult {
  final int controlTicks;
  final double simulatedTimeSeconds;
  final int processingTimeMs;
  final int motorCommandsCount;
  final double averageTickTimeMs;

  const SimulationResult({
    required this.controlTicks,
    required this.simulatedTimeSeconds,
    required this.processingTimeMs,
    required this.motorCommandsCount,
    required this.averageTickTimeMs,
  });

  factory SimulationResult.fromJson(Map<String, dynamic> json) =>
      SimulationResult(
        controlTicks: json['controlTicks'] as int,
        simulatedTimeSeconds: (json['simulatedTimeSeconds'] as num).toDouble(),
        processingTimeMs: json['processingTimeMs'] as int,
        motorCommandsCount: json['motorCommandsCount'] as int,
        averageTickTimeMs: (json['averageTickTimeMs'] as num).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'controlTicks': controlTicks,
        'simulatedTimeSeconds': simulatedTimeSeconds,
        'processingTimeMs': processingTimeMs,
        'motorCommandsCount': motorCommandsCount,
        'averageTickTimeMs': averageTickTimeMs,
      };
}
