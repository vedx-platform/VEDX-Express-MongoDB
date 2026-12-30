import 'package:flutter/material.dart';

final class AppRadius {
  AppRadius._();

  // Radius values
  static const double xsValue = 4;
  static const double smValue = 8;
  static const double mdValue = 12;
  static const double lgValue = 16;
  static const double xlValue = 24;
  static const double fullValue = 9999;

  // BorderRadius
  static const BorderRadius none = BorderRadius.zero;
  static const BorderRadius xs = BorderRadius.all(Radius.circular(4));
  static const BorderRadius sm = BorderRadius.all(Radius.circular(8));
  static const BorderRadius md = BorderRadius.all(Radius.circular(12));
  static const BorderRadius lg = BorderRadius.all(Radius.circular(16));
  static const BorderRadius xl = BorderRadius.all(Radius.circular(24));

  static const BorderRadius full = BorderRadius.all(Radius.circular(9999));
}
