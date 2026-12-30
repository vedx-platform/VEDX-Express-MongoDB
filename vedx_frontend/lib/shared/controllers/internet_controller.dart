import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';

class AppInternetController extends GetxController {
  final Connectivity _connectivity = Connectivity();
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;
  RxBool hasInternet = true.obs;
  RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    _initConnectivity();

    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _updateConnectionStatus,
    );
  }

  @override
  void onClose() {
    _connectivitySubscription.cancel();
    super.onClose();
  }

  Future<void> _initConnectivity() async {
    try {
      List<ConnectivityResult> result = await _connectivity.checkConnectivity();
      isLoading.value = false;
      hasInternet.value = !result.contains(ConnectivityResult.none);
    } catch (e) {
      isLoading.value = false;
      hasInternet.value = false;
    }
  }

  void _updateConnectionStatus(List<ConnectivityResult> result) {
    hasInternet.value = !result.contains(ConnectivityResult.none);
  }
}
