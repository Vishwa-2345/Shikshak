import 'package:flutter/material.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';

class LanguagePill extends StatelessWidget {
  final String language;
  final bool isSelected;

  const LanguagePill({
    super.key,
    required this.language,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.amberTint
            : AppColors.creamDark.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        language,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: isSelected ? AppColors.amber : AppColors.slateDeep,
        ),
      ),
    );
  }
}
