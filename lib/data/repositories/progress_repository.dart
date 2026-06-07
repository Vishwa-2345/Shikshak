import 'package:shikshak_setu/data/models/badge_model.dart';
import 'package:shikshak_setu/data/mock/mock_data.dart';

class ProgressRepository {
  static List<Badge> getBadges() => List.from(MockData.badges);

  static Map<String, double> getMonthlyCpdHours() =>
      Map.from(MockData.monthlyCpdHours);
}
