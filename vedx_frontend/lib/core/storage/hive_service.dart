import 'package:hive_flutter/hive_flutter.dart';
import 'package:vedx_frontend/core/storage/hive_encryption.dart';

class HiveService {
  static const String authBox = 'auth_box';
  static const String cacheBox = 'cache_box';
  static const String settingsBox = 'settings_box';
  static const String themeBox = 'theme_box';

  static List<int>? _encryptionKey;

  static Future<List<int>> _getOrCreateKey() async {
    if (_encryptionKey != null) return _encryptionKey!;
    _encryptionKey = await HiveEncryption.getKey();
    return _encryptionKey!;
  }

  static Future<void> init() async {
    await Hive.initFlutter();

    final encryptionKey = await _getOrCreateKey();
    final cipher = HiveAesCipher(encryptionKey);

    await Future.wait([
      Hive.openBox(authBox, encryptionCipher: cipher),
      Hive.openBox(cacheBox, encryptionCipher: cipher),
      Hive.openBox(settingsBox),
      Hive.openBox(themeBox),
    ]);
  }

  static Future<void> initCritical() async {
    await Hive.initFlutter();

    final encryptionKey = await _getOrCreateKey();
    final cipher = HiveAesCipher(encryptionKey);

    await Future.wait([
      Hive.openBox(authBox, encryptionCipher: cipher),
      Hive.openBox(themeBox),
      Hive.openBox(settingsBox),
    ]);
  }

  static Future<void> initNonCritical() async {
    final encryptionKey = await _getOrCreateKey();
    final cipher = HiveAesCipher(encryptionKey);

    await Future.wait([Hive.openBox(cacheBox, encryptionCipher: cipher)]);
  }

  static Box box(String name) => Hive.box(name);

  static Future<void> write(String box, String key, dynamic value) =>
      Hive.box(box).put(key, value);

  static T? read<T>(String box, String key, {T? defaultValue}) =>
      Hive.box(box).get(key, defaultValue: defaultValue);

  static Future<void> delete(String box, String key) =>
      Hive.box(box).delete(key);

  static Future<void> clearBox(String box) => Hive.box(box).clear();

  static bool contains(String box, String key) =>
      Hive.box(box).containsKey(key);
}
