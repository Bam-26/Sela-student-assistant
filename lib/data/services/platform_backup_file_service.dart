import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../domain/services/backup_file_service.dart';
import 'backup_validation.dart';

/// [BackupFileService] with share_plus (export) and file_picker (import).
class PlatformBackupFileService implements BackupFileService {
  const PlatformBackupFileService();

  @override
  Future<void> share(String json, String fileName) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}${Platform.pathSeparator}$fileName');
    await file.writeAsString(json, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/json')],
        subject: fileName,
      ),
    );
  }

  @override
  Future<String?> pickJson() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (file == null) return null;
    if (await file.xFile.length() > maxBackupBytes) {
      throw const FormatException('Backup too large');
    }
    final bytes = await file.xFile.readAsBytes();
    if (bytes.length > maxBackupBytes) {
      throw const FormatException('Backup too large');
    }
    return utf8.decode(bytes);
  }
}
