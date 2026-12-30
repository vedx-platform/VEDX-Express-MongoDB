import 'dart:io';
import 'package:flutter/foundation.dart';

class Mp4ParserUtil {
  Mp4ParserUtil._();

  /// Pure Dart MP4 duration extractor parsing movie header atom (`mvhd`).
  /// Returns duration in seconds, or `null` if not an MP4 or parsing fails.
  static Future<double?> getMp4Duration(File file) async {
    RandomAccessFile? raf;
    try {
      raf = await file.open(mode: FileMode.read);
      final int length = await raf.length();

      int pos = 0;
      while (pos < length - 8) {
        await raf.setPosition(pos);

        final header = await raf.read(8);
        if (header.length < 8) break;

        final bd = ByteData.sublistView(header);
        int size = bd.getUint32(0);
        final String type = String.fromCharCodes(header.sublist(4, 8));

        if (size == 1) {
          final sizeBytes = await raf.read(8);
          if (sizeBytes.length < 8) break;
          final bd64 = ByteData.sublistView(sizeBytes);
          size = bd64.getUint64(0);
          pos += 8;
        } else if (size == 0) {
          size = length - pos;
        }

        if (type == 'moov') {
          pos += 8;
          continue;
        }

        if (type == 'mvhd') {
          final mvhdHeader = await raf.read(size - 8);
          if (mvhdHeader.length < 12) break;

          final mbd = ByteData.sublistView(mvhdHeader);
          final int version = mbd.getUint8(0);

          int timescaleOffset = 12;
          int durationOffset = 16;
          bool isVersion1 = version == 1;

          if (isVersion1) {
            timescaleOffset = 20;
            durationOffset = 24;
          }

          final int timescale = mbd.getUint32(timescaleOffset);
          final int duration = isVersion1
              ? mbd.getUint64(durationOffset)
              : mbd.getUint32(durationOffset);

          if (timescale > 0) {
            return duration / timescale;
          }
          break;
        }

        pos += size;
      }
    } catch (e) {
      debugPrint("Mp4ParserUtil: Failed to parse MP4 duration: $e");
    } finally {
      await raf?.close();
    }
    return null;
  }
}
