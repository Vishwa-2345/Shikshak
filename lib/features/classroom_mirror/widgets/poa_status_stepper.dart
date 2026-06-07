import 'package:flutter/material.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/core/services/localization.dart';
import 'package:shikshak_setu/data/models/poa_model.dart';

class PoaStatusStepper extends StatelessWidget {
  final PoASubmission submission;
  final String lang;

  const PoaStatusStepper({
    super.key,
    required this.submission,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    final stages = [
      Localization.translate('mirror_form_stage_uploaded', lang),
      Localization.translate('mirror_form_stage_ai', lang),
      Localization.translate('mirror_form_stage_peer', lang),
      Localization.translate('mirror_form_stage_verified', lang),
    ];

    final progress = submission.progressPercent;
    final activeIndex = (progress * 4).floor().clamp(0, 3);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.amberTint,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.amberLight.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            Localization.translate('mirror_form_verify_status', lang),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.slateDeep,
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(stages.length, (i) {
            final completed = i <= activeIndex;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: completed ? AppColors.leaf : AppColors.creamDark,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: completed
                          ? const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 16,
                            )
                          : Text(
                              '${i + 1}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: completed
                                    ? Colors.white
                                    : AppColors.slateMuted,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    stages[i],
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: completed
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: completed
                          ? AppColors.slateDeep
                          : AppColors.slateMuted,
                    ),
                  ),
                  if (i < stages.length - 1 && completed)
                    Container(
                      margin: const EdgeInsets.only(left: 4),
                      width: 16,
                      child: const Icon(
                        Icons.arrow_forward_ios,
                        size: 10,
                        color: AppColors.leaf,
                      ),
                    ),
                ],
              ),
            );
          }),
          if (submission.aiFeedback != null) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Localization.translate('mirror_form_gemini_feedback', lang),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.amber,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    submission.aiFeedback!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.slateMid,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (submission.predictedBadge != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.emoji_events,
                  size: 14,
                  color: AppColors.amber,
                ),
                const SizedBox(width: 6),
                Text(
                  Localization.translate('mirror_form_earned_badge', lang, [
                    submission.predictedBadge!,
                  ]),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.leaf,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
