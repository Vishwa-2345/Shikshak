import 'package:flutter/material.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/core/services/localization.dart';

class CpdBarChart extends StatelessWidget {
  final Map<String, double> monthlyHours;
  final String lang;

  const CpdBarChart({
    super.key,
    required this.monthlyHours,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            Localization.translate('progress_monthly_activity', lang),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.slateDeep,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: monthlyHours.entries.map((entry) {
                final maxHours = monthlyHours.values.reduce(
                  (a, b) => a > b ? a : b,
                );
                final barHeight = maxHours > 0
                    ? (entry.value / maxHours) * 90
                    : 0.0;
                final monthLabel = Localization.localizeMonth(entry.key, lang);
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '${entry.value.toInt()}',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppColors.amber,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: barHeight.clamp(4.0, 90.0),
                          decoration: BoxDecoration(
                            color: AppColors.amber,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(6),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          monthLabel,
                          style: const TextStyle(
                            fontSize: 9,
                            color: AppColors.slateMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
