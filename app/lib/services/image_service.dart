import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:image/image.dart' as img;

import '../models/image_info.dart';

class ImageService {
  static Future<Map<String, dynamic>?> pickImage() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
        withData: true,
      );

      if (result == null || result.files.isEmpty) {
        return null;
      }

      final file = result.files.first;

      final Uint8List? bytes = file.bytes;

      if (bytes == null || bytes.isEmpty) {
        return null;
      }

      final img.Image? image = img.decodeImage(bytes);

      if (image == null) {
        return null;
      }

      final info = ImageInfoModel(
        name: file.name,
        width: image.width,
        height: image.height,
        sizeMB: bytes.length / (1024 * 1024),
      );

      return {
        'bytes': bytes,
        'info': info,
      };
    } catch (e) {
      return null;
    }
  }
}