import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shikshak_setu/data/models/competency.dart';
import 'package:shikshak_setu/data/models/adaptive_session.dart';
import 'package:shikshak_setu/data/models/student_profile.dart';
import 'package:shikshak_setu/core/knowledge/competency_graph.dart';
import 'package:shikshak_setu/core/knowledge/competency_graph_provider.dart';
import 'package:shikshak_setu/agents/student_modeling/response_encoder.dart';
import 'package:shikshak_setu/agents/student_modeling/mastery_predictor.dart';
import 'package:shikshak_setu/agents/student_modeling/cluster_engine.dart';
import 'package:shikshak_setu/agents/student_modeling/profile_store.dart';

class StudentModelingResult {
  final String studentId;
  final List<MasteryPredictionResult> predictions;
  final List<LearningGap> gaps;
  final List<ClusterGroup> groups;
  final String summary;

  const StudentModelingResult({
    required this.studentId,
    required this.predictions,
    required this.gaps,
    required this.groups,
    required this.summary,
  });
}

class StudentModelingAgent {
  final ResponseEncoder responseEncoder;
  final MasteryPredictor masteryPredictor;
  final ClusterEngine clusterEngine;
  final ProfileStore profileStore;
  final CompetencyGraph graph;

  StudentModelingAgent({
    required this.responseEncoder,
    required this.masteryPredictor,
    required this.clusterEngine,
    required this.profileStore,
    required this.graph,
  });

  void registerStudent(StudentProfile student) {
    profileStore.addStudent(student);
  }

  void registerStudents(List<StudentProfile> students) {
    profileStore.addStudents(students);
  }

  EncodedResponse encodeResponse(StudentResponse response) {
    return responseEncoder.encodeWithFeatures(response);
  }

  MasteryState updateMastery(
    String studentId,
    StudentResponse response,
    MasteryState currentState,
  ) {
    final updated = currentState.copyWith(
      correctCount: currentState.correctCount + (response.correct ? 1 : 0),
      questionCount: currentState.questionCount + 1,
      masteryProb: _bayesianUpdate(currentState.masteryProb, response.correct),
      lastUpdated: response.timestamp,
    );
    profileStore.updateMastery(studentId, updated);
    return updated;
  }

  MasteryPredictionResult predictMastery(
    String studentId,
    String competencyId,
  ) {
    final states = _masteryMap(studentId);
    return masteryPredictor.predict(studentId, competencyId, states);
  }

  Map<String, MasteryPredictionResult> predictAll(
    String studentId,
    List<Competency> competencies,
  ) {
    final states = _masteryMap(studentId);
    return masteryPredictor.predictAll(studentId, states, competencies);
  }

  List<LearningGap> detectGaps(String studentId, {double threshold = 0.8}) {
    final states = _masteryMap(studentId);
    final competencies = graph.all;
    final ranked = masteryPredictor.rankGaps(
      studentId,
      states,
      competencies,
      threshold: threshold,
    );

    final gaps = <LearningGap>[];
    for (final entry in ranked) {
      final gap = LearningGap(
        studentId: studentId,
        competencyId: entry.key,
        gapType: 'below_threshold',
        severity: entry.value,
        teacherConfidence: 0.0,
        confirmedByTeacher: false,
        detectedAt: DateTime.now(),
      );
      gaps.add(gap);
      profileStore.addGap(studentId, gap);
    }
    return gaps;
  }

  List<ClusterGroup> clusterClass(
    Map<String, List<StudentResponse>> responses,
  ) {
    return clusterEngine.clusterStudents(responses);
  }

  List<ClusterGroup> spectralCluster(
    Map<String, List<StudentResponse>> responses, {
    int k = 3,
  }) {
    return clusterEngine.clusterStudents(responses);
  }

  void confirmGap(String studentId, String competencyId, bool confirmed) {
    profileStore.confirmGap(studentId, competencyId, confirmed);
  }

  StudentModelingResult analyzeStudent(
    String studentId,
    List<StudentResponse> responses,
    List<Competency> relevantCompetencies,
  ) {
    for (final response in responses) {
      final current =
          profileStore.getMasteryForCompetency(
            studentId,
            response.questionId,
          ) ??
          MasteryState(
            studentId: studentId,
            competencyId: response.questionId,
            masteryProb: 0.5,
            lastUpdated: response.timestamp,
          );
      updateMastery(studentId, response, current);
    }

    final predictions = predictAll(studentId, relevantCompetencies);
    final gaps = detectGaps(studentId);
    final groupedResponses = {studentId: responses};
    final groups = clusterClass(groupedResponses);

    final gapCount = gaps.length;
    final avgMastery =
        predictions.values.fold(0.0, (sum, p) => sum + p.predictedMastery) /
        predictions.length;
    final summary =
        '${(avgMastery * 100).toStringAsFixed(0)}% avg mastery, '
        '$gapCount gaps detected';

    return StudentModelingResult(
      studentId: studentId,
      predictions: predictions.values.toList(),
      gaps: gaps,
      groups: groups,
      summary: summary,
    );
  }

  double _bayesianUpdate(double prior, bool correct) {
    final alpha = 1.0 + (correct ? 1 : 0);
    final beta = 1.0 + (correct ? 0 : 1);
    return (prior * 0.7 + (alpha / (alpha + beta)) * 0.3).clamp(0.0, 1.0);
  }

  Map<String, MasteryState> _masteryMap(String studentId) {
    final states = profileStore.getMasteryStates(studentId);
    return {for (final s in states) s.competencyId: s};
  }
}

final studentModelingAgentProvider = Provider<StudentModelingAgent>((ref) {
  final graph =
      ref.watch(competencyGraphProvider).valueOrNull ?? CompetencyGraph();
  final responseEncoder = ResponseEncoder();
  return StudentModelingAgent(
    responseEncoder: responseEncoder,
    masteryPredictor: MasteryPredictor(graph),
    clusterEngine: ClusterEngine(encoder: responseEncoder),
    profileStore: ProfileStore(),
    graph: graph,
  );
});
