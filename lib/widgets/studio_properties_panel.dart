import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/studio_service.dart';
import '../theme/studio_colors.dart';

class StudioPropertiesPanel extends StatelessWidget {
  const StudioPropertiesPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final service = context.watch<StudioService>();

    return Container(
      width: 260,
      decoration: const BoxDecoration(
        color: StudioColors.bgPanel,
        border: Border(
          left: BorderSide(color: StudioColors.border, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 44,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: StudioColors.border, width: 1),
              ),
            ),
            child: const Text(
              'Properties',
              style: TextStyle(
                color: StudioColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: service.hasImage
                ? _filled(service)
                : const Center(
                    child: Text(
                      'No Image Loaded',
                      style: TextStyle(
                        color: StudioColors.textMuted,
                        fontSize: 13,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _filled(StudioService service) {
    final opt = service.lastOptimization;
    final sim = service.lastSimulation;

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        _section('Image'),
        _row('Name', service.imageName ?? '—'),
        _row(
          'Size',
          service.imageWidth != null
              ? '${service.imageWidth} × ${service.imageHeight} px'
              : '—',
        ),
        _row('Tuft points', '${service.selectedDesign?.pointCount ?? 0}'),
        const SizedBox(height: 16),
        _section('C Engine'),
        _row('Backend', service.engineLabel),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _actionBtn(
                label: service.isOptimizing ? '…' : 'Optimize',
                onTap: service.isOptimizing ? null : service.optimizePath,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _actionBtn(
                label: service.isSimulating ? '…' : 'Simulate',
                onTap: service.isSimulating ? null : service.runSimulation,
              ),
            ),
          ],
        ),
        if (opt != null) ...[
          const SizedBox(height: 16),
          _section('Optimization'),
          _row('Original', '${opt.originalPathLength.toStringAsFixed(1)} mm'),
          _row('Optimized', '${opt.optimizedPathLength.toStringAsFixed(1)} mm'),
          _row('Saved', '${opt.improvementPercent.toStringAsFixed(1)}%'),
          _row('Time', '${opt.processingTimeMs} ms'),
        ],
        if (sim != null) ...[
          const SizedBox(height: 16),
          _section('Simulation'),
          _row('Ticks', '${sim.controlTicks}'),
          _row('Commands', '${sim.motorCommandsCount}'),
          _row('Sim time', '${sim.simulatedTimeSeconds.toStringAsFixed(2)} s'),
        ],
        const SizedBox(height: 16),
        TextButton(
          onPressed: service.clearImage,
          child: const Text(
            'Remove Image',
            style: TextStyle(color: StudioColors.danger),
          ),
        ),
      ],
    );
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: StudioColors.textMuted,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: StudioColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: StudioColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionBtn({required String label, VoidCallback? onTap}) {
    return Material(
      color: StudioColors.toolActive,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: StudioColors.accentMuted),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: StudioColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
