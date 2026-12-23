import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Stateless local JSON storage service for Dekorin Studio project drafts.
class ProjectStorageService {
  ProjectStorageService({Future<File> Function()? fileProvider})
    : _fileProvider = fileProvider ?? _defaultStorageFile;

  final Future<File> Function() _fileProvider;

  static Future<File> _defaultStorageFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/dekorin_drafts.json');
  }

  Future<List<Map<String, dynamic>>> readAll() async {
    try {
      final file = await _fileProvider();
      if (!await file.exists()) return [];

      final raw = await file.readAsString();
      if (raw.trim().isEmpty) return [];

      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];

      return decoded.whereType<Map<String, dynamic>>().toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> writeAll(List<Map<String, dynamic>> items) async {
    final file = await _fileProvider();
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode(items));
  }
}
