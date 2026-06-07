import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shikshak_setu/data/models/badge_model.dart';
import 'package:shikshak_setu/data/mock/mock_data.dart';
import 'package:shikshak_setu/features/dashboard/providers/dashboard_provider.dart';

class ProgressState {
  final int cpdCompleted;
  final int cpdTarget;
  final int badgesEarned;
  final List<Badge> badgeList;
  final Map<String, double> monthlyHours;
  final String clusterRank;

  const ProgressState({
    required this.cpdCompleted,
    required this.cpdTarget,
    required this.badgesEarned,
    required this.badgeList,
    required this.monthlyHours,
    this.clusterRank = '#1',
  });
}

final progressProvider = Provider<ProgressState>((ref) {
  final teacher = ref.watch(teacherProvider);
  final badges = ref.watch(badgesProvider);
  return ProgressState(
    cpdCompleted: teacher.cpdCompleted,
    cpdTarget: teacher.cpdTarget,
    badgesEarned: teacher.badgesEarned,
    badgeList: badges,
    monthlyHours: MockData.monthlyCpdHours,
  );
});
