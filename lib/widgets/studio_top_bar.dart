import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/studio_service.dart';
import '../theme/studio_colors.dart';

class StudioTopBar extends StatelessWidget {
  const StudioTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    final service = context.watch<StudioService>();

    return Container(
      height: 48,
      decoration: const BoxDecoration(
        color: StudioColors.bgPanel,
        border: Border(
          bottom: BorderSide(color: StudioColors.border, width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          const Text(
            'Rug CNC Studio',
            style: TextStyle(
              color: StudioColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: _menus(context, service)),
            ),
          ),
          const SizedBox(width: 8),
          _machineStatus(service),
          const SizedBox(width: 12),
          const CircleAvatar(
            radius: 14,
            backgroundColor: StudioColors.accent,
            child: Icon(Icons.person, size: 16, color: Colors.white),
          ),
        ],
      ),
    );
  }

  List<Widget> _menus(BuildContext context, StudioService service) {
    const items = ['File', 'Edit', 'View', 'Image', 'Machine', 'Help'];
    return items
        .map(
          (label) => Padding(
            padding: const EdgeInsets.only(right: 2),
            child: PopupMenuButton<String>(
              tooltip: label,
              offset: const Offset(0, 36),
              color: StudioColors.bgToolbar,
              onSelected: (value) => _onMenu(context, service, label, value),
              itemBuilder: (_) => _itemsFor(label),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Text(
                  label,
                  style: const TextStyle(
                    color: StudioColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
        )
        .toList();
  }

  List<PopupMenuEntry<String>> _itemsFor(String menu) {
    switch (menu) {
      case 'File':
        return const [
          PopupMenuItem(value: 'open', child: Text('Open Image…')),
          PopupMenuItem(value: 'clear', child: Text('Clear Image')),
          PopupMenuDivider(),
          PopupMenuItem(value: 'export', child: Text('Export Results')),
        ];
      case 'Image':
        return const [
          PopupMenuItem(value: 'open', child: Text('Load Image…')),
          PopupMenuItem(value: 'clear', child: Text('Remove Image')),
        ];
      case 'Machine':
        return const [
          PopupMenuItem(value: 'toggle', child: Text('Toggle Online/Offline')),
          PopupMenuItem(value: 'optimize', child: Text('Optimize Path (C)')),
          PopupMenuItem(value: 'simulate', child: Text('Run Simulation (C)')),
        ];
      case 'View':
        return const [
          PopupMenuItem(value: 'zoom_in', child: Text('Zoom In')),
          PopupMenuItem(value: 'zoom_out', child: Text('Zoom Out')),
          PopupMenuItem(value: 'zoom_100', child: Text('Zoom 100%')),
        ];
      default:
        return const [
          PopupMenuItem(value: 'about', child: Text('About Rug CNC Studio')),
        ];
    }
  }

  Future<void> _onMenu(
    BuildContext context,
    StudioService service,
    String menu,
    String value,
  ) async {
    switch (value) {
      case 'open':
        StudioActions.of(context)?.pickImage();
        break;
      case 'clear':
        service.clearImage();
        break;
      case 'toggle':
        service.toggleMachine();
        break;
      case 'optimize':
        await service.optimizePath();
        break;
      case 'simulate':
        await service.runSimulation();
        break;
      case 'zoom_in':
        service.zoomIn();
        break;
      case 'zoom_out':
        service.zoomOut();
        break;
      case 'zoom_100':
        service.setZoom(1.0);
        break;
      case 'about':
        if (context.mounted) {
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              backgroundColor: StudioColors.bgPanel,
              title: const Text('Rug CNC Studio'),
              content: Text(
                'Flutter front face + C path engine\nEngine: ${service.engineLabel}',
                style: const TextStyle(color: StudioColors.textSecondary),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
        break;
    }
  }

  Widget _machineStatus(StudioService service) {
    final online = service.machineOnline;
    return InkWell(
      onTap: service.toggleMachine,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              online ? Icons.wifi : Icons.wifi_off,
              size: 18,
              color: online ? StudioColors.ready : StudioColors.danger,
            ),
            const SizedBox(width: 6),
            Text(
              online ? 'Machine Online' : 'Machine Offline',
              style: TextStyle(
                color: online ? StudioColors.ready : StudioColors.danger,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lets the top bar trigger image picking without coupling to file_picker.
class StudioActions extends InheritedWidget {
  final VoidCallback pickImage;

  const StudioActions({
    super.key,
    required this.pickImage,
    required super.child,
  });

  static StudioActions? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<StudioActions>();
  }

  @override
  bool updateShouldNotify(StudioActions oldWidget) =>
      pickImage != oldWidget.pickImage;
}
