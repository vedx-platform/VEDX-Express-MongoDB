import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppTimedWidget extends StatefulWidget {
  final Widget widgetToShow;
  final int milliseconds;

  const AppTimedWidget({
    super.key,
    required this.widgetToShow,
    required this.milliseconds,
  });

  @override
  State<AppTimedWidget> createState() => _AppTimedWidgetState();
}

class _AppTimedWidgetState extends State<AppTimedWidget> {
  final RxBool _showWidget = true.obs;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    Future.delayed(Duration(milliseconds: widget.milliseconds), () {
      _showWidget.value = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => _showWidget.value ? widget.widgetToShow : const SizedBox.shrink(),
    );
  }
}
