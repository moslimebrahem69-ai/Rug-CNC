import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/studio_service.dart';
import '../theme/studio_colors.dart';
import '../widgets/studio_canvas.dart';
import '../widgets/studio_left_toolbar.dart';
import '../widgets/studio_properties_panel.dart';
import '../widgets/studio_status_bar.dart';
import '../widgets/studio_top_bar.dart';

/// Front face matching the Rug CNC Studio reference screenshot.
class StudioHomeScreen extends StatelessWidget {
  const StudioHomeScreen({super.key});

  Future<void> _pickImage(BuildContext context) async {
    final service = context.read<StudioService>();
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    final bytes = file.bytes;
    if (bytes == null) return;
    await service.loadImageBytes(bytes, file.name);
  }

  @override
  Widget build(BuildContext context) {
    return StudioActions(
      pickImage: () => _pickImage(context),
      child: Scaffold(
        backgroundColor: StudioColors.bgDeep,
        body: Column(
          children: [
            const StudioTopBar(),
            Expanded(
              child: Row(
                children: [
                  const StudioLeftToolbar(),
                  Expanded(
                    child: StudioCanvas(
                      onPickImage: () => _pickImage(context),
                    ),
                  ),
                  const StudioPropertiesPanel(),
                ],
              ),
            ),
            const StudioStatusBar(),
          ],
        ),
      ),
    );
  }
}
