import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/studio_service.dart';
import '../theme/studio_colors.dart';

class StudioStatusBar extends StatelessWidget {
  const StudioStatusBar({super.key});

  @override
  Widget build(BuildContext context) {
    final service = context.watch<StudioService>();
    final ready = !service.isOptimizing && !service.isSimulating;

    return Container(
      height: 28,
      decoration: const BoxDecoration(
        color: StudioColors.bgPanel,
        border: Border(
          top: BorderSide(color: StudioColors.border, width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: ready ? StudioColors.ready : StudioColors.accent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            service.statusMessage.isEmpty ? 'Ready' : service.statusMessage,
            style: const TextStyle(
              color: StudioColors.textSecondary,
              fontSize: 11,
            ),
          ),
          const Spacer(),
          Text(
            'X: ${service.cursorX.toStringAsFixed(0)}  Y: ${service.cursorY.toStringAsFixed(0)}',
            style: const TextStyle(
              color: StudioColors.textMuted,
              fontSize: 11,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 18),
          Text(
            'Zoom ${(service.zoom * 100).round()}%',
            style: const TextStyle(
              color: StudioColors.textMuted,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
