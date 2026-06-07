import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/core/services/localization.dart';
import 'package:shikshak_setu/features/dashboard/providers/dashboard_provider.dart';
import 'package:shikshak_setu/features/peer_cluster/providers/cluster_provider.dart';
import 'package:shikshak_setu/features/peer_cluster/widgets/cluster_diagram.dart';
import 'package:shikshak_setu/features/peer_cluster/widgets/peer_recipe_card.dart';
import 'package:shikshak_setu/features/peer_cluster/widgets/share_solution_fab.dart';

class ClusterScreen extends ConsumerWidget {
  const ClusterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cluster = ref.watch(clusterProvider);
    final teacher = ref.watch(teacherProvider);
    final lang = teacher.language;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.leafTint,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.groups,
                                color: AppColors.leaf,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    teacher.cluster,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.slateDeep,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    Localization.translate(
                                      'cluster_joined',
                                      lang,
                                      [teacher.clusterSize.toString()],
                                    ),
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
                        const SizedBox(height: 10),
                        Text(
                          Localization.translate('cluster_header_desc', lang, [
                            teacher.cluster,
                          ]),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.slateMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    Localization.translate('cluster_map_title', lang),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.slateDeep,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 120,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const ClusterDiagram(),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      Localization.translate('cluster_connected_count', lang),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.slateMuted,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    Localization.translate('cluster_recipes_feed', lang),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.slateDeep,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (cluster.isLoading)
                    const Center(child: CircularProgressIndicator())
                  else
                    ...cluster.recipes.map(
                      (r) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: PeerRecipeCard(
                          recipe: r,
                          lang: lang,
                          onThumbsUp: () => ref
                              .read(clusterProvider.notifier)
                              .toggleThumbsUp(r.id),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Positioned(
              bottom: 20,
              right: 20,
              child: ShareSolutionFab(
                lang: lang,
                onShare: (problem, solution, subject) {
                  ref
                      .read(clusterProvider.notifier)
                      .shareRecipe(problem, solution, subject);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
