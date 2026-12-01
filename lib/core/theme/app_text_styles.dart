import 'package:flutter/material.dart';
import 'app_colors.dart';

abstract final class AppTextStyles {
  static const heading = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    color: AppColors.text,
    letterSpacing: -0.7,
  );

  static const title = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w800,
    color: AppColors.text,
  );

  static const subtitle = TextStyle(
    fontSize: 14,
    color: AppColors.muted,
    height: 1.5,
  );

  static const body = TextStyle(
    fontSize: 14,
    color: AppColors.text,
    height: 1.5,
  );
}
