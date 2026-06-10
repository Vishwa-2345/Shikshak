import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shikshak_setu/data/models/competency.dart';
import 'package:shikshak_setu/data/models/student_profile.dart';
import 'package:shikshak_setu/core/knowledge/competency_graph_provider.dart';

class DiagnosticsState {
  final String? selectedCompetencyId;
  final String? selectedStudentId;
  final String? selectedGrade;
  final String? selectedSubject;
  final List<Competency> availableCompetencies;
  final List<StudentProfile> availableStudents;
  final bool isPlanning;

  const DiagnosticsState({
    this.selectedCompetencyId,
    this.selectedStudentId,
    this.selectedGrade,
    this.selectedSubject,
    this.availableCompetencies = const [],
    this.availableStudents = const [],
    this.isPlanning = false,
  });

  DiagnosticsState copyWith({
    String? selectedCompetencyId,
    String? selectedStudentId,
    String? selectedGrade,
    String? selectedSubject,
    List<Competency>? availableCompetencies,
    List<StudentProfile>? availableStudents,
    bool? isPlanning,
  }) {
    return DiagnosticsState(
      selectedCompetencyId: selectedCompetencyId,
      selectedStudentId: selectedStudentId,
      selectedGrade: selectedGrade ?? this.selectedGrade,
      selectedSubject: selectedSubject ?? this.selectedSubject,
      availableCompetencies:
          availableCompetencies ?? this.availableCompetencies,
      availableStudents: availableStudents ?? this.availableStudents,
      isPlanning: isPlanning ?? this.isPlanning,
    );
  }
}

class DiagnosticsNotifier extends StateNotifier<DiagnosticsState> {
  final Ref _ref;

  DiagnosticsNotifier(this._ref) : super(const DiagnosticsState());

  void selectCompetency(String id) {
    state = state.copyWith(selectedCompetencyId: id, isPlanning: true);
  }

  void selectStudent(String id) {
    state = state.copyWith(selectedStudentId: id);
  }

  void selectGrade(String grade) {
    state = state.copyWith(selectedGrade: grade);
  }

  void selectSubject(String subject) {
    state = state.copyWith(selectedSubject: subject);
  }

  void startPlanning() {
    final graph = _ref.read(competencyGraphProvider).valueOrNull;
    if (graph != null) {
      final competencies =
          state.selectedSubject != null && state.selectedGrade != null
          ? graph.getBySubjectAndGrade(
              state.selectedSubject!,
              state.selectedGrade!,
            )
          : graph.all;
      state = state.copyWith(
        isPlanning: true,
        availableCompetencies: competencies,
      );
    } else {
      state = state.copyWith(isPlanning: true);
    }
  }

  void reset() {
    state = const DiagnosticsState();
  }
}

final diagnosticsProvider =
    StateNotifierProvider<DiagnosticsNotifier, DiagnosticsState>(
      (ref) => DiagnosticsNotifier(ref),
    );
