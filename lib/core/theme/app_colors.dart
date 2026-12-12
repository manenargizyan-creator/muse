import 'package:flutter/material.dart';

abstract final class AppColors {
  // Brand colors
  static const purple = Color(0xFF7656E8);
  static const purpleLight = Color(0xFFEDE8FF);
  static const blue = Color(0xFF3985ED);
  static const emerald = Color(0xFF18B89A);

  // Light mode
  static const background = Color(0xFFF7F5FF);
  static const surface = Colors.white;

  static const text = Color(0xFF24213A);
  static const muted = Color(0xFF858198);
  static const border = Color(0xFFEAE7F3);

  // Dark mode
  static const darkBackground = Color(0xFF171622);
  static const darkSurface = Color(0xFF252333);

  static const darkText = Color(0xFFF4F1FF);
  static const darkMuted = Color(0xFFAAA5BD);
  static const darkBorder = Color(0xFF39364A);

  // Other
  static const error = Color(0xFFE45D70);
}
