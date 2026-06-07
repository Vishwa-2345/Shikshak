import 'package:flutter/material.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/core/services/localization.dart';
import 'package:shikshak_setu/data/models/badge_model.dart' as models;

class BadgeGrid extends StatelessWidget {
  final List<models.Badge> badges;
  final String lang;

  const BadgeGrid({super.key, required this.badges, required this.lang});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          Localization.translate('progress_milestones_title', lang),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.slateDeep,
          ),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.85,
          ),
          itemCount: badges.length,
          itemBuilder: (context, index) {
            final badge = badges[index];
            return _BadgeTile(badge: badge, lang: lang);
          },
        ),
      ],
    );
  }
}

class _BadgeTile extends StatelessWidget {
  final models.Badge badge;
  final String lang;

  const _BadgeTile({required this.badge, required this.lang});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: badge.isEarned ? AppColors.leafTint : AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: badge.isEarned ? AppColors.leaf : AppColors.creamDark,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(badge.emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 4),
          Text(
            Localization.localizedBadgeTitle(badge.title, lang),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: badge.isEarned ? AppColors.leaf : AppColors.slateMuted,
            ),
          ),
          const SizedBox(height: 2),
          if (badge.isEarned && badge.earnedDate != null)
            Text(
              badge.earnedDate!,
              style: const TextStyle(fontSize: 8, color: AppColors.leaf),
            )
          else
            Text(
              Localization.translate('progress_requirement', lang, [
                badge.cpdRequirement.toString(),
              ]),
              style: const TextStyle(fontSize: 8, color: AppColors.slateMuted),
            ),
        ],
      ),
    );
  }
}
