import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive/hive.dart';

class HiveEncryption {
  static const _keyName = 'HIVE_ENCRYPTION_KEY';
  static const _secureStorage = FlutterSecureStorage();

  /// Get or create encryption key
  static Future<List<int>> getKey() async {
    final stored = await _secureStorage.read(key: _keyName);

    if (stored != null) {
      return base64Url.decode(stored);
    }

    final key = Hive.generateSecureKey();
    await _secureStorage.write(key: _keyName, value: base64Url.encode(key));

    return key;
  }
}
