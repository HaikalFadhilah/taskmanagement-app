import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class AppProgressBar extends StatelessWidget {
  final double value; // 0..1
  final double height;
  final Color? trackColor;

  const AppProgressBar({super.key, required this.value, this.height = 8, this.trackColor});

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0);
    final done = v >= 1.0;
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: trackColor ?? AppColors.lavender,
        borderRadius: BorderRadius.circular(99),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: v == 0 ? 0.001 : v,
        child: Container(
          decoration: BoxDecoration(
            color: done ? AppColors.success : null,
            gradient: done ? null : AppColors.gradientPrimary,
            borderRadius: BorderRadius.circular(99),
          ),
        ),
      ),
    );
  }
}
