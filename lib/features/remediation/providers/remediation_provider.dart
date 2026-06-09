import 'package:flutter_riverpod/flutter_riverpod.dart';

class RemediationActivityItem {
  final String id;
  final String title;
  final String description;
  final String type;
  final int durationMinutes;
  final String? dialCode;

  const RemediationActivityItem({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.durationMinutes,
    this.dialCode,
  });
}

class RemediationPlanItem {
  final String studentId;
  final String studentName;
  final String competencyId;
  final String competencyName;
  final double severity;
  final List<RemediationActivityItem> activities;
  final String teacherGuidance;

  const RemediationPlanItem({
    required this.studentId,
    required this.studentName,
    required this.competencyId,
    required this.competencyName,
    required this.severity,
    required this.activities,
    required this.teacherGuidance,
  });
}

class RemediationState {
  final List<RemediationPlanItem> plans;
  final String? filterStudentId;
  final String? filterCompetencyId;

  const RemediationState({
    this.plans = const [],
    this.filterStudentId,
    this.filterCompetencyId,
  });

  List<RemediationPlanItem> get filteredPlans {
    var items = plans;
    if (filterStudentId != null) {
      items = items.where((p) => p.studentId == filterStudentId).toList();
    }
    if (filterCompetencyId != null) {
      items = items.where((p) => p.competencyId == filterCompetencyId).toList();
    }
    return items;
  }

  RemediationState copyWith({
    List<RemediationPlanItem>? plans,
    String? filterStudentId,
    String? filterCompetencyId,
  }) {
    return RemediationState(
      plans: plans ?? this.plans,
      filterStudentId: filterStudentId,
      filterCompetencyId: filterCompetencyId,
    );
  }
}

class RemediationNotifier extends StateNotifier<RemediationState> {
  RemediationNotifier() : super(const RemediationState());

  void loadPlans(List<RemediationPlanItem> plans) {
    state = state.copyWith(plans: plans);
  }

  void filterByStudent(String? studentId) {
    state = state.copyWith(filterStudentId: studentId);
  }

  void filterByCompetency(String? competencyId) {
    state = state.copyWith(filterCompetencyId: competencyId);
  }

  void reset() {
    state = const RemediationState();
  }
}

final remediationProvider =
    StateNotifierProvider<RemediationNotifier, RemediationState>(
      (ref) => RemediationNotifier(),
    );
