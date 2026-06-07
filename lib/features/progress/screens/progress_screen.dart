import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/core/services/localization.dart';
import 'package:shikshak_setu/features/progress/providers/progress_provider.dart';
import 'package:shikshak_setu/features/progress/widgets/stat_summary_row.dart';
import 'package:shikshak_setu/features/progress/widgets/cpd_bar_chart.dart';
import 'package:shikshak_setu/features/progress/widgets/badge_grid.dart';
import 'package:shikshak_setu/features/progress/widgets/diksha_sync_card.dart';
import 'package:shikshak_setu/features/dashboard/providers/dashboard_provider.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final teacher = ref.watch(teacherProvider);
    final lang = teacher.language;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 90),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Localization.translate('progress_title', lang),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.slateDeep,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                Localization.translate('progress_sub', lang),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.slateMuted,
                ),
              ),
              const SizedBox(height: 16),
              StatSummaryRow(progress: progress, lang: lang),
              const SizedBox(height: 16),
              CpdBarChart(monthlyHours: progress.monthlyHours, lang: lang),
              const SizedBox(height: 16),
              Container(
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
                      Localization.translate('progress_nep_title', lang),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.slateDeep,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      Localization.translate('progress_nep_desc', lang, [
                        progress.cpdCompleted.toString(),
                      ]),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.slateMuted,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress.cpdCompleted / progress.cpdTarget,
                        color: AppColors.amber,
                        backgroundColor: AppColors.creamDark,
                        minHeight: 10,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${progress.cpdCompleted}/${progress.cpdTarget} hrs',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.amber,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              BadgeGrid(badges: progress.badgeList, lang: lang),
              const SizedBox(height: 16),
              const DikshaSyncCard(),
            ],
          ),
        ),
      ),
    );
  }
}
