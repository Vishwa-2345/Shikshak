import 'package:flutter/material.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/core/services/localization.dart';

class PreviousQueries extends StatelessWidget {
  final List<String> queries;
  final String lang;
  final ValueChanged<String> onTap;

  const PreviousQueries({
    super.key,
    required this.queries,
    required this.lang,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (queries.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          Localization.translate('ask_ai_recent_queries', lang),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.slateDeep,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: queries.map((q) {
            return GestureDetector(
              onTap: () => onTap(q),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.creamDark),
                ),
                child: Text(
                  q,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.slateMid,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
