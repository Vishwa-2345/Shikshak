import 'package:flutter/material.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/core/services/localization.dart';

class AiReasoningChip extends StatelessWidget {
  final String response;
  final String lang;
  final VoidCallback onClear;

  const AiReasoningChip({
    super.key,
    required this.response,
    required this.lang,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.amber,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Gemini AI',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: onClear,
                child: const Icon(
                  Icons.close,
                  size: 16,
                  color: AppColors.slateMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            Localization.translate('ask_ai_teaching_prescription', lang),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.slateDeep,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            response,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.slateMid,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
