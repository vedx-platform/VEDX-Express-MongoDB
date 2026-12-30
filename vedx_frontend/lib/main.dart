import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/app.dart';
import 'package:vedx_frontend/app/bootstrap.dart';

Future<void> main() async {
  // 1️⃣ Critical startup (Flutter engine binding, env, Hive critical boxes, ApiClient)
  await AppBootstrap.initCritical();

  // 2️⃣ Mount root widget tree (TTFF optimization)
  runApp(const VedxApp());

  // 3️⃣ Defer non-critical background initialization (Network, Notifications, Socket, etc.)
  AppBootstrap.initDeferred();
}
