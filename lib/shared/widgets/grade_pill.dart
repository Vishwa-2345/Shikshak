import 'package:flutter/material.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';

class GradePill extends StatelessWidget {
  final String grade;

  const GradePill({super.key, required this.grade});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.creamDark.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        grade,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: AppColors.slateDeep,
        ),
      ),
    );
  }
}
