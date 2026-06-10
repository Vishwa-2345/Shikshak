import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shikshak_setu/agents/student_modeling/student_modeling_agent.dart';

class GapDisplayItem {
  final String studentId;
  final String studentName;
  final String competencyId;
  final String competencyName;
  final double severity;
  final double masteryProb;
  final bool confirmedByTeacher;

  const GapDisplayItem({
    required this.studentId,
    required this.studentName,
    required this.competencyId,
    required this.competencyName,
    required this.severity,
    required this.masteryProb,
    this.confirmedByTeacher = false,
  });
}

class GapsState {
  final List<GapDisplayItem> allGaps;
  final String? filterStudentId;
  final String? filterCompetencyId;
  final bool showOnlyUnconfirmed;
  final String sortBy;

  const GapsState({
    this.allGaps = const [],
    this.filterStudentId,
    this.filterCompetencyId,
    this.showOnlyUnconfirmed = false,
    this.sortBy = 'severity',
  });

  List<GapDisplayItem> get filteredGaps {
    var items = allGaps;
    if (filterStudentId != null) {
      items = items.where((g) => g.studentId == filterStudentId).toList();
    }
    if (filterCompetencyId != null) {
      items = items.where((g) => g.competencyId == filterCompetencyId).toList();
    }
    if (showOnlyUnconfirmed) {
      items = items.where((g) => !g.confirmedByTeacher).toList();
    }
    switch (sortBy) {
      case 'severity':
        items = List.from(items)
          ..sort((a, b) => b.severity.compareTo(a.severity));
        break;
      case 'mastery':
        items = List.from(items)
          ..sort((a, b) => a.masteryProb.compareTo(b.masteryProb));
        break;
      case 'student':
        items = List.from(items)
          ..sort((a, b) => a.studentName.compareTo(b.studentName));
        break;
    }
    return items;
  }

  int get totalGaps => allGaps.length;
  int get unconfirmedGaps => allGaps.where((g) => !g.confirmedByTeacher).length;
  int get confirmedGaps => allGaps.where((g) => g.confirmedByTeacher).length;

  GapsState copyWith({
    List<GapDisplayItem>? allGaps,
    String? filterStudentId,
    String? filterCompetencyId,
    bool? showOnlyUnconfirmed,
    String? sortBy,
  }) {
    return GapsState(
      allGaps: allGaps ?? this.allGaps,
      filterStudentId: filterStudentId,
      filterCompetencyId: filterCompetencyId,
      showOnlyUnconfirmed: showOnlyUnconfirmed ?? this.showOnlyUnconfirmed,
      sortBy: sortBy ?? this.sortBy,
    );
  }
}

class GapsNotifier extends StateNotifier<GapsState> {
  final Ref _ref;

  GapsNotifier(this._ref) : super(const GapsState());

  void loadGaps(List<GapDisplayItem> gaps) {
    state = state.copyWith(allGaps: gaps);
  }

  void loadFromAgent(String studentId) {
    final agent = _ref.read(studentModelingAgentProvider);
    final profile = agent.profileStore.getStudent(studentId);
    if (profile == null) return;

    final masteryStates = agent.profileStore.getMasteryStates(studentId);
    final gaps = <GapDisplayItem>[];
    for (final ms in masteryStates) {
      if (ms.masteryProb < 0.7) {
        gaps.add(
          GapDisplayItem(
            studentId: studentId,
            studentName: profile.name,
            competencyId: ms.competencyId,
            competencyName: ms.competencyId,
            severity: 1.0 - ms.masteryProb,
            masteryProb: ms.masteryProb,
          ),
        );
      }
    }
    state = state.copyWith(allGaps: gaps);
  }

  void filterByStudent(String? studentId) {
    state = state.copyWith(filterStudentId: studentId);
  }

  void filterByCompetency(String? competencyId) {
    state = state.copyWith(filterCompetencyId: competencyId);
  }

  void toggleUnconfirmedOnly() {
    state = state.copyWith(showOnlyUnconfirmed: !state.showOnlyUnconfirmed);
  }

  void sortBy(String field) {
    state = state.copyWith(sortBy: field);
  }

  void reset() {
    state = const GapsState();
  }
}

final gapsProvider = StateNotifierProvider<GapsNotifier, GapsState>(
  (ref) => GapsNotifier(ref),
);
