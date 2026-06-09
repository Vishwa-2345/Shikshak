import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/core/services/localization.dart';
import 'package:shikshak_setu/features/dashboard/providers/dashboard_provider.dart';
import 'package:shikshak_setu/features/remediation/providers/remediation_provider.dart';

class RemediationScreen extends ConsumerWidget {
  const RemediationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(remediationProvider);
    final teacher = ref.watch(teacherProvider);
    final lang = teacher.language;
    final plans = state.filteredPlans;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                decoration: const BoxDecoration(color: AppColors.white),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Localization.translate('rem_title', lang),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.slateDeep,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      Localization.translate('rem_sub', lang),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.slateMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (plans.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    children: [
                      Icon(
                        Icons.auto_stories,
                        size: 48,
                        color: AppColors.slateMuted,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        Localization.translate('rem_empty', lang),
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppColors.slateMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final plan = plans[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 4,
                    ),
                    child: Card(
                      color: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: plan.severity > 0.7
                                        ? AppColors.coralTint
                                        : AppColors.leafTint,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.receipt_long,
                                    color: plan.severity > 0.7
                                        ? AppColors.coral
                                        : AppColors.leaf,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        plan.competencyName,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.slateDeep,
                                        ),
                                      ),
                                      Text(
                                        '${plan.studentName} • ${(plan.severity * 100).toStringAsFixed(0)}% ${Localization.translate('gaps_severity', lang)}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.slateMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              Localization.translate('rem_activities', lang),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.slateMuted,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ...plan.activities.map(
                              (activity) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.cream,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 32,
                                        height: 32,
                                        decoration: BoxDecoration(
                                          color: _activityColor(
                                            activity.type,
                                          ).withValues(alpha: 0.12),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          _activityIcon(activity.type),
                                          color: _activityColor(activity.type),
                                          size: 16,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              activity.title,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.slateDeep,
                                              ),
                                            ),
                                            Text(
                                              '${activity.durationMinutes} min',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: AppColors.slateMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (activity.dialCode != null)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.slateMid
                                                .withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Text(
                                            'DIAL ${activity.dialCode}',
                                            style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.slateMid,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }, childCount: plans.length),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 90)),
          ],
        ),
      ),
    );
  }

  Color _activityColor(String type) {
    switch (type) {
      case 'hands_on':
        return AppColors.amber;
      case 'worksheet':
        return AppColors.slateMid;
      case 'group':
        return AppColors.leaf;
      case 'diagnostic':
        return AppColors.coral;
      default:
        return AppColors.slateMuted;
    }
  }

  IconData _activityIcon(String type) {
    switch (type) {
      case 'hands_on':
        return Icons.handyman_outlined;
      case 'worksheet':
        return Icons.article_outlined;
      case 'group':
        return Icons.people_outline;
      case 'diagnostic':
        return Icons.quiz_outlined;
      default:
        return Icons.circle_outlined;
    }
  }
}
