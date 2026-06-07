import 'package:flutter/material.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';

class DurationBadge extends StatelessWidget {
  final String duration;

  const DurationBadge({super.key, required this.duration});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.leafTint,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        duration,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: AppColors.leaf,
        ),
      ),
    );
  }
}
