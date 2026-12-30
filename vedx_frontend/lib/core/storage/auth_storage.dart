import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:uuid/uuid.dart';
import 'package:vedx_frontend/core/storage/hive_service.dart';
import 'package:vedx_frontend/core/storage/models/local_account.dart';
import 'package:vedx_frontend/shared/utils/json_utils.dart';

/// =========================================================
/// AUTH STORAGE (Account-Centric Stateful Authentication Storage)
/// =========================================================
class AuthStorage {
  /* ================== BOX ================== */
  static const _box = HiveService.authBox;

  /* ================== KEYS ================== */
  static const _accountsKey = 'ACCOUNTS_MAP';
  static const _activeUserIdKey = 'ACTIVE_USER_ID';
  static const _deviceIdKey = 'DEVICE_ID';
  static const _deviceNameKey = 'DEVICE_NAME';

  /* =========================================================
     ACTIVE ACCOUNT & TOKEN (Single Source of Truth)
  ========================================================= */

  static String? get activeUserId {
    final explicitId = HiveService.read(_box, _activeUserIdKey);
    if (explicitId != null && explicitId.toString().isNotEmpty) {
      return explicitId.toString();
    }
    return activeAccount?.userId;
  }

  static LocalAccount? get activeAccount {
    final explicitId = HiveService.read(_box, _activeUserIdKey);
    if (explicitId != null) {
      final acc = getAccount(explicitId.toString());
      if (acc != null) return acc;
    }
    for (final a in accounts.values) {
      if (a.active) return a;
    }
    return accounts.isNotEmpty ? accounts.values.first : null;
  }

  static String? get token => activeAccount?.token;
  static String? get activeMembershipId => activeAccount?.activeMembershipId;
  static String? get activeOrganizationId => activeAccount?.activeOrganizationId;
  static String? get activeCampusId => activeAccount?.activeCampusId;
  static String? get activeRoleId => activeAccount?.activeRoleId;
  static String? get activeRole => activeAccount?.activeRole;

  static Future<void> setActiveMembershipId(String membershipId) async {
    final active = activeAccount;
    if (active == null) return;
    final updated = active.copyWith(activeMembershipId: membershipId);
    await saveAccount(updated);
  }

  static Future<void> setActiveMembershipContext({
    required String membershipId,
    String? organizationId,
    String? campusId,
    String? roleId,
    String? role,
  }) async {
    final active = activeAccount;
    if (active == null) return;
    final updated = active.copyWith(
      activeMembershipId: membershipId,
      activeOrganizationId: organizationId,
      activeCampusId: campusId,
      activeRoleId: roleId,
      activeRole: role,
    );
    await saveAccount(updated);
  }

  /* =========================================================
     ACCOUNTS (Multi-User Support)
  ========================================================= */

  static Map<String, dynamic> get _rawAccounts {
    final raw = HiveService.read(_box, _accountsKey);
    if (raw == null) return <String, dynamic>{};
    return JsonUtils.toMap(raw);
  }

  static Map<String, LocalAccount> get accounts =>
      _rawAccounts.map((k, v) => MapEntry(k, LocalAccount.fromJson(v)));

  /// Save or update an account in the local registry
  static Future<void> saveAccount(LocalAccount account) async {
    final map = Map<String, dynamic>.from(_rawAccounts);

    final existing = map[account.userId] != null
        ? LocalAccount.fromJson(map[account.userId])
        : null;

    final updated = account.copyWith(
      token: account.token ?? existing?.token,
      activeMembershipId:
          account.activeMembershipId ?? existing?.activeMembershipId,
      name: account.name.isNotEmpty ? account.name : (existing?.name ?? ''),
      username: account.username.isNotEmpty
          ? account.username
          : (existing?.username ?? ''),
      avatarUrl: account.avatarUrl ?? existing?.avatarUrl,
    );

    map[account.userId] = updated.toJson();
    await HiveService.write(_box, _accountsKey, map);
  }

  static LocalAccount? getAccount(String userId) {
    final raw = _rawAccounts[userId];
    return raw == null ? null : LocalAccount.fromJson(raw);
  }

  static Future<void> removeAccount(String userId) async {
    final map = Map<String, dynamic>.from(_rawAccounts);
    final account = getAccount(userId);

    if (account == null) return;

    map.remove(userId);
    await HiveService.write(_box, _accountsKey, map);

    final currentActiveId = HiveService.read(_box, _activeUserIdKey);
    if (currentActiveId == userId || account.active) {
      await HiveService.delete(_box, _activeUserIdKey);

      // If other accounts exist, activate the next one
      if (map.isNotEmpty) {
        final nextUserId = map.keys.first;
        await setActiveAccount(nextUserId);
      }
    }
  }

  /* =========================================================
     ACTIVE STATE SWITCHING
  ========================================================= */

  /// Changes the active account
  static Future<void> setActiveAccount(String userId) async {
    final map = Map<String, dynamic>.from(_rawAccounts);

    if (!map.containsKey(userId)) {
      throw StateError("Account $userId not found in storage");
    }

    // Mark other accounts inactive
    map.forEach((key, value) {
      final acc = LocalAccount.fromJson(value);
      map[key] = acc.copyWith(active: key == userId).toJson();
    });

    // Mark selected account active
    final target = LocalAccount.fromJson(map[userId]);
    final updatedTarget = target.copyWith(
      active: true,
      lastUsed: DateTime.now(),
    );
    map[userId] = updatedTarget.toJson();

    await HiveService.write(_box, _accountsKey, map);
    await HiveService.write(_box, _activeUserIdKey, userId);
  }

  /* =========================================================
     DEVICE IDENTITY
  ========================================================= */

  static String? get deviceId => HiveService.read(_box, _deviceIdKey);
  static String? get deviceName => HiveService.read(_box, _deviceNameKey);

  static Future<String> get requireDeviceId async {
    String? id = HiveService.read(_box, _deviceIdKey);
    if (id != null) return id;
    await _initDeviceInfo();
    return HiveService.read(_box, _deviceIdKey)!;
  }

  static Future<String> get requireDeviceName async {
    String? name = HiveService.read(_box, _deviceNameKey);
    if (name != null) return name;
    await _initDeviceInfo();
    return HiveService.read(_box, _deviceNameKey)!;
  }

  static Future<void> _initDeviceInfo() async {
    final info = DeviceInfoPlugin();
    String deviceId = const Uuid().v4();
    String deviceName;

    try {
      if (kIsWeb) {
        final web = await info.webBrowserInfo;
        deviceName = "Web Browser (${web.browserName.name})";
      } else if (Platform.isAndroid) {
        final android = await info.androidInfo;
        deviceName = "${android.manufacturer} ${android.model}";
      } else if (Platform.isIOS) {
        final ios = await info.iosInfo;
        deviceName = ios.name;
      } else if (Platform.isWindows) {
        final windows = await info.windowsInfo;
        deviceName = "Windows PC (${windows.computerName})";
      } else if (Platform.isMacOS) {
        final mac = await info.macOsInfo;
        deviceName = "Mac (${mac.computerName})";
      } else if (Platform.isLinux) {
        final linux = await info.linuxInfo;
        deviceName = "Linux (${linux.name})";
      } else {
        deviceName = "Unknown Client";
      }
    } catch (e) {
      deviceName = "Unknown Client (Error: $e)";
    }

    await HiveService.write(_box, _deviceIdKey, deviceId);
    await HiveService.write(_box, _deviceNameKey, deviceName);
  }

  /* =========================================================
     SESSION STATUS & LOGOUT
  ========================================================= */

  static bool get isLoggedIn =>
      token != null && token!.isNotEmpty && activeUserId != null;

  static bool hasValidSession() {
    return isLoggedIn;
  }

  /// Full logout: Removes active account from device
  static Future<void> logoutActiveAccount() async {
    final currentId = activeUserId;
    if (currentId != null) {
      await removeAccount(currentId);
    } else {
      await clearAll();
    }
  }

  static Future<void> clearAll() async {
    await HiveService.delete(_box, _activeUserIdKey);
    await HiveService.delete(_box, _accountsKey);
    await HiveService.delete(_box, _deviceIdKey);
    await HiveService.delete(_box, _deviceNameKey);
  }
}
