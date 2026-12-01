import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class MuseAvatar extends StatelessWidget {
  const MuseAvatar({
    super.key,
    this.initials = 'M',
    this.size = 44,
    this.backgroundColor,
  });

  final String initials;
  final double size;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: backgroundColor ?? AppColors.purpleLight,
      child: Text(
        initials,
        style: TextStyle(
          color: AppColors.purple,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.34,
        ),
      ),
    );
  }
}
