import 'dart:convert';

import 'package:file_picker/file_picker.dart';

import '../../domain/services/timetable_file_picker.dart';

/// [TimetableFilePicker] using the platform file picker (`.html`/`.htm`).
class PlatformTimetableFilePicker implements TimetableFilePicker {
  const PlatformTimetableFilePicker();

  @override
  Future<String?> pickHtml() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['html', 'htm'],
    );
    if (file == null) return null;
    if (await file.xFile.length() > 5 * 1024 * 1024) {
      throw const FormatException('Timetable too large');
    }
    final bytes = await file.xFile.readAsBytes();
    if (bytes.length > 5 * 1024 * 1024) {
      throw const FormatException('Timetable too large');
    }
    return utf8.decode(bytes, allowMalformed: true);
  }
}
