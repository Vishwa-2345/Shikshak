import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/core/services/localization.dart';
import 'package:shikshak_setu/features/dashboard/providers/dashboard_provider.dart';
import 'package:shikshak_setu/features/gaps/providers/gaps_provider.dart';

class GapsScreen extends ConsumerWidget {
  const GapsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gapsProvider);
    final teacher = ref.watch(teacherProvider);
    final lang = teacher.language;
    final items = state.filteredGaps;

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
                      Localization.translate('gaps_title', lang),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.slateDeep,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${state.totalGaps} ${Localization.translate('gaps_total', lang)}, '
                      '${state.unconfirmedGaps} ${Localization.translate('gaps_unconfirmed', lang)}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.slateMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                child: Row(
                  children: [
                    _summaryBadge(
                      '${state.totalGaps}',
                      Localization.translate('gaps_total', lang),
                      AppColors.coral,
                    ),
                    const SizedBox(width: 8),
                    _summaryBadge(
                      '${state.confirmedGaps}',
                      Localization.translate('gaps_confirmed', lang),
                      AppColors.leaf,
                    ),
                    const SizedBox(width: 8),
                    _summaryBadge(
                      '${state.unconfirmedGaps}',
                      Localization.translate('gaps_unconfirmed', lang),
                      AppColors.amber,
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _sortChip(
                        Localization.translate('gaps_sort_severity', lang),
                        state.sortBy == 'severity',
                        () =>
                            ref.read(gapsProvider.notifier).sortBy('severity'),
                      ),
                      const SizedBox(width: 6),
                      _sortChip(
                        Localization.translate('gaps_sort_mastery', lang),
                        state.sortBy == 'mastery',
                        () => ref.read(gapsProvider.notifier).sortBy('mastery'),
                      ),
                      const SizedBox(width: 6),
                      _sortChip(
                        Localization.translate('gaps_sort_student', lang),
                        state.sortBy == 'student',
                        () => ref.read(gapsProvider.notifier).sortBy('student'),
                      ),
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: () => ref
                            .read(gapsProvider.notifier)
                            .toggleUnconfirmedOnly(),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: state.showOnlyUnconfirmed
                                ? AppColors.amberTint
                                : AppColors.creamDark,
                            borderRadius: BorderRadius.circular(10),
                            border: state.showOnlyUnconfirmed
                                ? Border.all(color: AppColors.amber, width: 1)
                                : null,
                          ),
                          child: Text(
                            Localization.translate(
                              'gaps_unconfirmed_only',
                              lang,
                            ),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: state.showOnlyUnconfirmed
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: state.showOnlyUnconfirmed
                                  ? AppColors.amber
                                  : AppColors.slateMuted,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (items.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    children: [
                      Icon(Icons.check_circle, size: 48, color: AppColors.leaf),
                      const SizedBox(height: 12),
                      Text(
                        Localization.translate('gaps_no_gaps', lang),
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
                  final gap = items[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 4,
                    ),
                    child: Card(
                      color: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: gap.confirmedByTeacher
                                    ? AppColors.leafTint
                                    : gap.severity > 0.7
                                    ? AppColors.coralTint
                                    : AppColors.amberTint,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                gap.confirmedByTeacher
                                    ? Icons.check
                                    : Icons.warning_amber,
                                color: gap.confirmedByTeacher
                                    ? AppColors.leaf
                                    : gap.severity > 0.7
                                    ? AppColors.coral
                                    : AppColors.amber,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    gap.competencyName,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.slateDeep,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${gap.studentName} • ${(gap.masteryProb * 100).toStringAsFixed(0)}% ${Localization.translate('gaps_mastery', lang)}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.slateMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: gap.severity > 0.7
                                    ? AppColors.coralTint
                                    : AppColors.amberTint,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${(gap.severity * 100).toStringAsFixed(0)}%',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: gap.severity > 0.7
                                      ? AppColors.coral
                                      : AppColors.amber,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }, childCount: items.length),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 90)),
          ],
        ),
      ),
    );
  }

  Widget _summaryBadge(String value, String label, Color color) {
    return Expanded(
      child: Card(
        color: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.slateMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sortChip(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.amberTint : AppColors.creamDark,
          borderRadius: BorderRadius.circular(10),
          border: active ? Border.all(color: AppColors.amber, width: 1) : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
            color: active ? AppColors.amber : AppColors.slateMuted,
          ),
        ),
      ),
    );
  }
}
