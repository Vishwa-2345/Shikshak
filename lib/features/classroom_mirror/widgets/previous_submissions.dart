import 'package:flutter/material.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/core/services/localization.dart';
import 'package:shikshak_setu/data/models/poa_model.dart';

class PreviousSubmissions extends StatelessWidget {
  final List<PoASubmission> submissions;
  final String lang;

  const PreviousSubmissions({
    super.key,
    required this.submissions,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    if (submissions.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          Localization.translate('mirror_form_history', lang),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.slateDeep,
          ),
        ),
        const SizedBox(height: 10),
        ...submissions.map((s) {
          final isVerified = s.status == 'Verified';
          return Card(
            color: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isVerified
                          ? AppColors.leafTint
                          : AppColors.amberTint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isVerified ? Icons.check_circle : Icons.hourglass_empty,
                      color: isVerified ? AppColors.leaf : AppColors.amber,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${s.subject} - ${s.grade}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.slateDeep,
                          ),
                        ),
                        Text(
                          s.timestamp,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.slateMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (s.aiFeedback != null)
                    GestureDetector(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.creamDark,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          Localization.translate('mirror_form_ai_notes', lang),
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: AppColors.slateDeep,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),
                  Text(
                    s.status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isVerified ? AppColors.leaf : AppColors.amber,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
