import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shikshak_setu/data/models/competency.dart';
import 'package:shikshak_setu/agents/teacher_copilot/teacher_copilot_agent.dart';
import 'package:shikshak_setu/agents/student_modeling/student_modeling_agent.dart';
import 'package:shikshak_setu/core/knowledge/competency_graph_provider.dart';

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
  final Ref _ref;

  RemediationNotifier(this._ref) : super(const RemediationState());

  void loadPlans(List<RemediationPlanItem> plans) {
    state = state.copyWith(plans: plans);
  }

  Future<void> loadFromAgent(String studentId) async {
    final copilot = _ref.read(teacherCopilotAgentProvider);
    final modeling = _ref.read(studentModelingAgentProvider);
    final graph = _ref.read(competencyGraphProvider).valueOrNull;
    final profile = modeling.profileStore.getStudent(studentId);
    if (profile == null) return;

    final gaps = modeling.profileStore.getConfirmedGaps(studentId);
    final plans = <RemediationPlanItem>[];
    for (final gap in gaps) {
      final competency =
          graph?.get(gap.competencyId) ??
          Competency(
            id: gap.competencyId,
            code: '',
            title: gap.competencyId,
            titleLocal: '',
            subject: '',
            grade: '',
          );
      final result = await copilot.generateRemediationPlan(
        studentId: studentId,
        studentName: profile.name,
        gap: gap,
        competency: competency,
      );
      final plan = result.remediationPlan;
      if (plan == null) continue;
      plans.add(
        RemediationPlanItem(
          studentId: studentId,
          studentName: profile.name,
          competencyId: gap.competencyId,
          competencyName: plan.competencyName,
          severity: gap.severity,
          activities: plan.activities
              .map(
                (a) => RemediationActivityItem(
                  id: a.id,
                  title: a.title,
                  description: a.description,
                  type: a.type,
                  durationMinutes: a.durationMinutes,
                  dialCode: a.dialCode,
                ),
              )
              .toList(),
          teacherGuidance: plan.teacherGuidance,
        ),
      );
    }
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
      (ref) => RemediationNotifier(ref),
    );
