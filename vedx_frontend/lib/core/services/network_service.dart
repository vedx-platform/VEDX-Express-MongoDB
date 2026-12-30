import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

class NetworkService {
  static final Connectivity _connectivity = Connectivity();
  static final StreamController<bool> _connectionController =
      StreamController<bool>.broadcast();

  static Stream<bool> get connectionStream => _connectionController.stream;
  static bool _isConnected = true;

  /* ======================================================
     INITIALIZE NETWORK LISTENER
  ====================================================== */
  static Future<void> init() async {
    _connectivity.onConnectivityChanged.listen((
      List<ConnectivityResult> results,
    ) {
      bool connected =
          results.isNotEmpty &&
          results.any((r) => r != ConnectivityResult.none);

      if (_isConnected != connected) {
        _isConnected = connected;
        _connectionController.add(connected);
      }
    });

    final result = await _connectivity.checkConnectivity();
    _isConnected =
        result.isNotEmpty && result.any((r) => r != ConnectivityResult.none);
  }

  /* ======================================================
     ACCESSORS
  ====================================================== */
  static bool get isConnected => _isConnected;

  static Future<bool> checkConnection() async {
    final result = await _connectivity.checkConnectivity();
    return result.isNotEmpty && result.any((r) => r != ConnectivityResult.none);
  }

  static void dispose() {
    _connectionController.close();
  }
}
