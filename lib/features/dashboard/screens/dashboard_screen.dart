import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/core/services/localization.dart';
import 'package:shikshak_setu/features/dashboard/providers/dashboard_provider.dart';
import 'package:shikshak_setu/features/dashboard/widgets/cpd_progress_ring.dart';
import 'package:shikshak_setu/features/dashboard/widgets/todays_challenge_card.dart';
import 'package:shikshak_setu/features/dashboard/widgets/quick_actions_grid.dart';
import 'package:shikshak_setu/features/dashboard/widgets/recent_modules_row.dart';
import 'package:shikshak_setu/features/dashboard/widgets/diksha_sync_banner.dart';
import 'package:shikshak_setu/shared/layout/app_top_bar.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teacher = ref.watch(teacherProvider);
    final modules = ref.watch(modulesProvider);
    final lang = teacher.language;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: AppTopBar(teacher: teacher, lang: lang),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Card(
                color: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 110,
                        height: 110,
                        child: CPDProgressRing(
                          completed: teacher.cpdCompleted,
                          target: teacher.cpdTarget,
                          lang: lang,
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              Localization.translate('dash_cpd_target', lang),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.slateDeep,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: teacher.cpdCompleted / teacher.cpdTarget,
                                color: AppColors.amber,
                                backgroundColor: AppColors.creamDark,
                                minHeight: 8,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '${Localization.translate('progress_remaining_stat', lang)}: ${Localization.translate('progress_hours', lang, [(teacher.cpdTarget - teacher.cpdCompleted).toString()])}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.slateMuted,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '🏅 ${teacher.badgesEarned}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.leaf,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: TodaysChallengeCard(
              lang: lang,
              modules: modules,
              onComplete: (id) =>
                  ref.read(modulesProvider.notifier).completeModule(id),
            ),
          ),
          SliverToBoxAdapter(
            child: QuickActionsGrid(
              lang: lang,
              onNavigate: (route) => context.go(route),
            ),
          ),
          SliverToBoxAdapter(
            child: RecentModulesRow(
              lang: lang,
              modules: modules,
              onComplete: (id) =>
                  ref.read(modulesProvider.notifier).completeModule(id),
            ),
          ),
          SliverToBoxAdapter(child: const DikshaSyncBanner()),
          const SliverToBoxAdapter(child: SizedBox(height: 90)),
        ],
      ),
    );
  }
}
