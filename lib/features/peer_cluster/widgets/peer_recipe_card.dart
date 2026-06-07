import 'package:flutter/material.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/data/models/peer_recipe_model.dart';
import 'package:shikshak_setu/shared/widgets/avatar_widget.dart';

class PeerRecipeCard extends StatelessWidget {
  final PeerRecipe recipe;
  final String lang;
  final VoidCallback onThumbsUp;

  const PeerRecipeCard({
    super.key,
    required this.recipe,
    required this.lang,
    required this.onThumbsUp,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AvatarWidget(name: recipe.teacher, size: 32),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recipe.teacher,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.slateDeep,
                        ),
                      ),
                      Text(
                        recipe.school,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.slateMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (recipe.isNew)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.leafTint,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'NEW',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: AppColors.leaf,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.coralTint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Problem: ${recipe.problem}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.slateDeep,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              recipe.solution,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.slateMid,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.slateDeep.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    recipe.subject,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.slateDeep,
                    ),
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: onThumbsUp,
                  child: Row(
                    children: [
                      Icon(
                        recipe.isLikedByMe
                            ? Icons.thumb_up
                            : Icons.thumb_up_outlined,
                        size: 16,
                        color: recipe.isLikedByMe
                            ? AppColors.amber
                            : AppColors.slateMuted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        recipe.thumbsUp.toString(),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: recipe.isLikedByMe
                              ? AppColors.amber
                              : AppColors.slateMuted,
                        ),
                      ),
                    ],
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
