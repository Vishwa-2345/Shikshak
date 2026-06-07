import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shikshak_setu/core/services/gemini_service.dart';
import 'package:shikshak_setu/data/models/peer_recipe_model.dart';
import 'package:shikshak_setu/data/mock/mock_data.dart';

class ClusterState {
  final List<PeerRecipe> recipes;
  final bool isLoading;

  const ClusterState({this.recipes = MockData.recipes, this.isLoading = false});

  ClusterState copyWith({List<PeerRecipe>? recipes, bool? isLoading}) {
    return ClusterState(
      recipes: recipes ?? this.recipes,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class ClusterNotifier extends StateNotifier<ClusterState> {
  ClusterNotifier() : super(const ClusterState());

  void toggleThumbsUp(String recipeId) {
    state = state.copyWith(
      recipes: state.recipes.map((r) {
        if (r.id == recipeId) {
          final isLikingNow = !r.isLikedByMe;
          final countOffset = isLikingNow ? 1 : -1;
          return r.copyWith(
            isLikedByMe: isLikingNow,
            thumbsUp: r.thumbsUp + countOffset,
          );
        }
        return r;
      }).toList(),
    );
  }

  Future<void> shareRecipe(
    String problem,
    String solution,
    String subject,
  ) async {
    if (problem.trim().isEmpty || solution.trim().isEmpty) return;
    state = state.copyWith(isLoading: true);

    try {
      final rawDiscussion =
          'Problem: $problem. Solution: $solution. Subject: $subject.';
      final recipe = await GeminiService.summarizeToRecipe(rawDiscussion);
      state = state.copyWith(
        recipes: [recipe, ...state.recipes],
        isLoading: false,
      );
    } catch (_) {
      final recipe = PeerRecipe(
        id: 'user_rec_${DateTime.now().millisecondsSinceEpoch}',
        problem: problem,
        solution: solution,
        teacher: 'Meena Deshpande',
        school: 'Zilla Parishad Primary School No. 14',
        thumbsUp: 1,
        isNew: true,
        subject: subject,
      );
      state = state.copyWith(
        recipes: [recipe, ...state.recipes],
        isLoading: false,
      );
    }
  }
}

final clusterProvider = StateNotifierProvider<ClusterNotifier, ClusterState>(
  (ref) => ClusterNotifier(),
);
