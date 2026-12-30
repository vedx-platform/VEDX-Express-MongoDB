import 'dart:async';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:vedx_frontend/core/api/api_endpoints.dart';
import 'package:vedx_frontend/core/storage/auth_storage.dart';
import 'package:vedx_frontend/shared/utils/app_logger.dart';

class SocketService {
  SocketService._internal();
  static final SocketService instance = SocketService._internal();

  io.Socket? _socket;
  bool _isConnecting = false;

  final StreamController<String> _permissionsController =
      StreamController<String>.broadcast();
  final StreamController<bool> _adminController =
      StreamController<bool>.broadcast();

  Stream<String> get permissionsStream => _permissionsController.stream;
  Stream<bool> get adminStream => _adminController.stream;
  bool get isConnected => _socket?.connected ?? false;
  bool get isConnecting => _isConnecting;

  /* =========================================================
     🔌 CONNECT
  ========================================================= */

  void connect() {
    AppLogger.info(
      "🔌 Socket: connect() called. isConnected=$isConnected, isConnecting=$_isConnecting",
    );
    if (isConnected) {
      AppLogger.info("🔌 Socket: Already connected. Skipping.");
      return;
    }
    if (_isConnecting) {
      AppLogger.info("🔌 Socket: Connection already in progress. Skipping.");
      return;
    }

    final userId = AuthStorage.activeUserId;
    final token = AuthStorage.token;

    AppLogger.info(
      "🔌 Socket: activeUserId=$userId, token=${token != null ? 'PRESENT (len=${token.length})' : 'NULL'}",
    );

    if (userId == null || token == null) {
      AppLogger.warn(
        "🔌 Socket: Connection skipped due to missing userId or token.",
      );
      return;
    }

    final socketUrl = Uri.parse(ApiEndpoints.baseUrl).origin;
    AppLogger.info("🔌 Socket: Connecting to $socketUrl");

    _isConnecting = true;

    try {
      _socket = io.io(
        socketUrl,
        io.OptionBuilder()
            .setTransports(['websocket', 'polling'])
            .setQuery({'token': token})
            .enableReconnection()
            .disableAutoConnect()
            .build(),
      );
    } catch (e) {
      _isConnecting = false;
      AppLogger.error("❌ Socket: Setup error: $e");
      return;
    }

    /* ================= EVENTS ================= */

    _socket!.onConnect((_) {
      _isConnecting = false;
      AppLogger.info("🔌 Socket: Connected successfully! ID: ${_socket!.id}");
    });

    _socket!.onDisconnect((reason) {
      _isConnecting = false;
      AppLogger.warn("🔌 Socket: Disconnected! Reason: $reason");
    });

    _socket!.onConnectError((err) {
      _isConnecting = false;
      AppLogger.error("🔌 Socket: Connection error: $err");
    });

    _socket!.onError((err) {
      _isConnecting = false;
      AppLogger.error("🔌 Socket: General error: $err");
    });

    // Logging all events for maximum debuggability
    _socket!.onAny((event, data) {
      AppLogger.info(
        "🔌 Socket [onAny]: Event '$event' received with data: $data",
      );
    });

    _socket!.on('auth:init', (data) {
      AppLogger.info(
        "🔌 Socket: Received 'auth:init' event with data: $data (Type: ${data.runtimeType})",
      );
      final perms = _extractPermissions(data);
      AppLogger.info(
        "🔌 Socket: Extracted permissions from 'auth:init': $perms",
      );
      if (perms != null) {
        _permissionsController.add(perms);
      }
      final isAdmin = _extractIsAdmin(data);
      if (isAdmin != null) {
        _adminController.add(isAdmin);
      }
    });

    _socket!.on('auth:permissions:update', (data) {
      AppLogger.info(
        "🔌 Socket: Received 'auth:permissions:update' event with data: $data (Type: ${data.runtimeType})",
      );
      final perms = _extractPermissions(data);
      AppLogger.info(
        "🔌 Socket: Extracted permissions from 'auth:permissions:update': $perms",
      );
      if (perms != null) {
        _permissionsController.add(perms);
      }
      final isAdmin = _extractIsAdmin(data);
      if (isAdmin != null) {
        _adminController.add(isAdmin);
      }
    });

    // Connect AFTER listeners are registered
    AppLogger.info("🔌 Socket: Initiating connection to $socketUrl...");
    _socket!.connect();
  }

  /* =========================================================
     🔁 RECONNECT
  ========================================================= */

  void reconnect() {
    AppLogger.info("🔌 Socket: reconnect() called");
    disconnect();
    connect();
  }

  /* =========================================================
     🔌 DISCONNECT
  ========================================================= */

  void disconnect() {
    AppLogger.info("🔌 Socket: disconnect() called");
    _isConnecting = false;
    _socket?.offAny();
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }

  /* =========================================================
     🛠️ HELPERS
  ========================================================= */

  String? _extractPermissions(dynamic data) {
    if (data == null) return null;

    if (data is Map) {
      return data['permissions']?.toString();
    }

    if (data is List && data.isNotEmpty) {
      final first = data.first;
      if (first is Map) {
        return first['permissions']?.toString();
      }
      return first?.toString();
    }

    return data.toString();
  }

  bool? _extractIsAdmin(dynamic data) {
    if (data == null || data is! Map) return null;
    final val = data['isAdmin'];
    if (val is bool) return val;
    if (val is String) return val.toLowerCase() == 'true';
    return null;
  }
}
