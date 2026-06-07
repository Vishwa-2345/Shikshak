import 'package:shikshak_setu/data/models/peer_recipe_model.dart';
import 'package:shikshak_setu/data/mock/mock_data.dart';

class ClusterRepository {
  static List<PeerRecipe> getRecipes() => List.from(MockData.recipes);
}
