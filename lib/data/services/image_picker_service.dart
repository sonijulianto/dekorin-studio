import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:image_picker/image_picker.dart';

/// Result returned when the user picks an image from the device gallery.
class PickedPhoto {
  const PickedPhoto({required this.path, required this.aspectRatio});

  final String path;
  final double aspectRatio;
}

/// Service wrapping [ImagePicker] to select photos and read their aspect ratios.
class ImagePickerService {
  ImagePickerService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<PickedPhoto?> pickFromGallery() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 95,
    );
    if (file == null) return null;

    final ratio = await _readAspectRatio(file.path);
    return PickedPhoto(path: file.path, aspectRatio: ratio);
  }

  /// Opens the gallery multi-picker to select multiple photos at once (up to [limit]).
  Future<List<String>> pickMultiFromGallery({int? limit}) async {
    final files = await _picker.pickMultiImage(
      imageQuality: 95,
      limit: limit != null && limit >= 2 ? limit : null,
    );
    if (limit != null && files.length > limit) {
      return files.take(limit).map((f) => f.path).toList();
    }
    return files.map((f) => f.path).toList();
  }

  Future<double> _readAspectRatio(String path) async {
    try {
      final bytes = await File(path).readAsBytes();
      final completer = Completer<ui.Image>();
      ui.decodeImageFromList(bytes, completer.complete);
      final image = await completer.future;
      final ratio = image.width / image.height;
      image.dispose();
      return ratio.isFinite && ratio > 0 ? ratio : 1.0;
    } catch (_) {
      return 1.0;
    }
  }
}
