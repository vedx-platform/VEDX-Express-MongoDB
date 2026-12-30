import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class FileUtils {
  /// Pick a file using file_picker
  static Future<File?> pickFile({List<String>? allowedExtensions}) async {
    final result = await FilePicker.pickFiles(
      type: allowedExtensions != null ? FileType.custom : FileType.any,
      allowedExtensions: allowedExtensions,
    );
    if (result != null && result.files.single.path != null) {
      return File(result.files.single.path!);
    }
    return null;
  }

  static Future<String> getMimeType(File file) async {
    // 1️⃣ Try content-based detection (first 12 bytes)
    try {
      final headerBytes = await file.openRead(0, 12).first;
      final mimeFromBytes = lookupMimeType('', headerBytes: headerBytes);
      if (mimeFromBytes != null) {
        return mimeFromBytes;
      }
    } catch (_) {}

    // 2️⃣ Fallback to extension
    final ext = path.extension(file.path).toLowerCase();
    final mimeFromExt = lookupMimeType(ext);
    if (mimeFromExt != null) {
      return mimeFromExt;
    }

    // 3️⃣ Absolute fallback
    return 'application/octet-stream';
  }

  /// Get app documents directory
  static Future<Directory> getAppDir() async {
    return await getApplicationDocumentsDirectory();
  }

  /// Save text data to local file
  static Future<File> saveText(String fileName, String content) async {
    final dir = await getAppDir();
    final file = File("${dir.path}/$fileName");
    return await file.writeAsString(content);
  }

  /// Read text data from local file
  static Future<String> readText(String fileName) async {
    final dir = await getAppDir();
    final file = File("${dir.path}/$fileName");
    if (await file.exists()) {
      return await file.readAsString();
    } else {
      throw Exception("File not found");
    }
  }

  /// Delete a file
  static Future<void> deleteFile(String fileName) async {
    final dir = await getAppDir();
    final file = File("${dir.path}/$fileName");
    if (await file.exists()) {
      await file.delete();
    }
  }
}
