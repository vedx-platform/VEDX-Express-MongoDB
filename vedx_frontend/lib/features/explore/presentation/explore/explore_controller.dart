import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ExploreController extends GetxController {
  final searchQuery = ''.obs;

  final allModules = <ExploreModule>[];

  List<ExploreModule> get filteredModules {
    if (searchQuery.isEmpty) return allModules;
    return allModules
        .where(
          (m) => m.name.toLowerCase().contains(searchQuery.value.toLowerCase()),
        )
        .toList();
  }
}

class ExploreModule {
  final String name;
  final String route;
  final IconData icon;
  final Color color;

  ExploreModule(this.name, this.route, this.icon, this.color);
}
