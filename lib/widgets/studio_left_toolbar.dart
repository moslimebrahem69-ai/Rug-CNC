import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/studio_service.dart';
import '../theme/studio_colors.dart';

class StudioLeftToolbar extends StatelessWidget {
  const StudioLeftToolbar({super.key});

  @override
  Widget build(BuildContext context) {
    final service = context.watch<StudioService>();

    final tools = <(StudioTool, IconData, String)>[
      (StudioTool.sparkles, Icons.auto_awesome, 'AI Assist'),
      (StudioTool.grid, Icons.grid_on, 'Canvas Grid'),
      (StudioTool.image, Icons.image_outlined, 'Image'),
      (StudioTool.crop, Icons.crop, 'Crop'),
      (StudioTool.palette, Icons.palette_outlined, 'Colors'),
      (StudioTool.path, Icons.timeline, 'Tuft Path'),
      (StudioTool.link, Icons.link, 'Link'),
    ];

    return Container(
      width: 56,
      decoration: const BoxDecoration(
        color: StudioColors.bgToolbar,
        border: Border(
          right: BorderSide(color: StudioColors.border, width: 1),
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          for (final (tool, icon, tip) in tools)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Tooltip(
                message: tip,
                child: InkWell(
                  onTap: () => service.setActiveTool(tool),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: service.activeTool == tool
                          ? StudioColors.toolActive
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: service.activeTool == tool
                            ? StudioColors.accentMuted
                            : Colors.transparent,
                      ),
                    ),
                    child: Icon(
                      icon,
                      size: 20,
                      color: service.activeTool == tool
                          ? StudioColors.textPrimary
                          : StudioColors.textMuted,
                    ),
                  ),
                ),
              ),
            ),
          const Spacer(),
          Container(
            width: 36,
            height: 36,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: StudioColors.hazardYellow, width: 1),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  StudioColors.hazardYellow,
                  StudioColors.hazardBlack,
                  StudioColors.hazardYellow,
                  StudioColors.hazardBlack,
                ],
                stops: [0.0, 0.25, 0.5, 0.75],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
