import 'package:flutter/material.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/core/services/localization.dart';
import 'package:shikshak_setu/features/progress/providers/progress_provider.dart';

class StatSummaryRow extends StatelessWidget {
  final ProgressState progress;
  final String lang;

  const StatSummaryRow({super.key, required this.progress, required this.lang});

  @override
  Widget build(BuildContext context) {
    final remaining = progress.cpdTarget - progress.cpdCompleted;
    return Row(
      children: [
        _StatCard(
          value: '${progress.cpdCompleted}',
          label: Localization.translate('progress_completed_stat', lang),
          color: AppColors.leaf,
        ),
        const SizedBox(width: 10),
        _StatCard(
          value: '$remaining',
          label: Localization.translate('progress_remaining_stat', lang),
          color: AppColors.coral,
        ),
        const SizedBox(width: 10),
        _StatCard(
          value: '${progress.badgesEarned}',
          label: Localization.translate('progress_badges_stat', lang),
          color: AppColors.amber,
        ),
        const SizedBox(width: 10),
        _StatCard(
          value: progress.clusterRank,
          label: Localization.translate('progress_rank_stat', lang),
          color: AppColors.slateDeep,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _StatCard({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: AppColors.slateMuted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
