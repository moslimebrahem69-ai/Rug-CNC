import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:image/image.dart' as img;

import '../models/image_info.dart';

class ImageService {
  static Future<Map<String, dynamic>?> pickImage() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );

    if (result == null) return null;

    final file = result.files.first;

    if (file.bytes == null) return null;

    final Uint8List bytes = file.bytes!;

    final img.Image? image = img.decodeImage(bytes);

    if (image == null) return null;

    final info = ImageInfoModel(
      name: file.name,
      width: image.width,
      height: image.height,
      sizeMB: file.size / (1024 * 1024),
    );

    return {
      "bytes": bytes,
      "info": info,
    };
  }
}