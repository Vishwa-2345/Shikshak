import 'package:flutter/material.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/core/services/localization.dart';
import 'package:shikshak_setu/data/models/module_model.dart';
import 'package:shikshak_setu/shared/widgets/duration_badge.dart';

class ModuleResultCard extends StatelessWidget {
  final Module module;
  final String lang;

  const ModuleResultCard({super.key, required this.module, required this.lang});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    Localization.localizedModuleTitle(
                      module.title,
                      module.titleEn,
                      lang,
                    ),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.slateDeep,
                    ),
                  ),
                ),
                DurationBadge(duration: module.duration),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              module.approach,
              style: const TextStyle(fontSize: 12, color: AppColors.slateMuted),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.star, color: AppColors.amber, size: 14),
                const SizedBox(width: 4),
                Text(
                  module.rating.toString(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.amber,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  module.language,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.slateMuted,
                  ),
                ),
                const Spacer(),
                Text(
                  module.whyMatched,
                  style: const TextStyle(
                    fontSize: 10,
                    fontStyle: FontStyle.italic,
                    color: AppColors.slateMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
