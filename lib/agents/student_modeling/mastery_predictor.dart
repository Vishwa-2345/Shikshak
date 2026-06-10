import 'package:shikshak_setu/data/models/adaptive_session.dart';
import 'package:shikshak_setu/data/models/competency.dart';
import 'package:shikshak_setu/core/knowledge/competency_graph.dart';

class MasteryPredictionResult {
  final String studentId;
  final String competencyId;
  final double predictedMastery;
  final double confidence;
  final int requiredResponses;

  const MasteryPredictionResult({
    required this.studentId,
    required this.competencyId,
    required this.predictedMastery,
    required this.confidence,
    required this.requiredResponses,
  });
}

class MasteryPredictor {
  final CompetencyGraph graph;

  MasteryPredictor(this.graph);

  MasteryPredictionResult predict(
    String studentId,
    String competencyId,
    Map<String, MasteryState> masteryStates,
  ) {
    final direct = masteryStates[competencyId];
    if (direct != null && direct.questionCount >= 3) {
      return MasteryPredictionResult(
        studentId: studentId,
        competencyId: competencyId,
        predictedMastery: direct.masteryProb,
        confidence: direct.confidenceUpper - direct.confidenceLower,
        requiredResponses: 0,
      );
    }

    final competency = graph.get(competencyId);
    if (competency == null) {
      return MasteryPredictionResult(
        studentId: studentId,
        competencyId: competencyId,
        predictedMastery: 0.5,
        confidence: 0.0,
        requiredResponses: 3,
      );
    }

    final prereqStates = competency.prerequisites
        .map((id) => masteryStates[id])
        .where((s) => s != null && s.questionCount > 0)
        .cast<MasteryState>()
        .toList();

    if (prereqStates.isEmpty) {
      return MasteryPredictionResult(
        studentId: studentId,
        competencyId: competencyId,
        predictedMastery: 0.5,
        confidence: 0.0,
        requiredResponses: 3,
      );
    }

    var weightSum = 0.0;
    var weightedMastery = 0.0;
    for (final state in prereqStates) {
      final weight = state.questionCount.toDouble();
      weightSum += weight;
      weightedMastery += state.masteryProb * weight;
    }
    final predictedFromPrereqs = weightSum > 0
        ? weightedMastery / weightSum
        : 0.5;

    var predicted = predictedFromPrereqs;
    var confidence = 0.0;

    if (direct != null) {
      confidence = direct.confidenceUpper - direct.confidenceLower;
      if (direct.questionCount > 0) {
        predicted = (predicted * 0.4) + (direct.masteryProb * 0.6);
      }
    } else {
      confidence = prereqStates.length / 5.0;
    }

    return MasteryPredictionResult(
      studentId: studentId,
      competencyId: competencyId,
      predictedMastery: predicted.clamp(0.0, 1.0),
      confidence: confidence.clamp(0.0, 1.0),
      requiredResponses: direct != null
          ? (3 - direct.questionCount).clamp(0, 3)
          : 3,
    );
  }

  Map<String, MasteryPredictionResult> predictAll(
    String studentId,
    Map<String, MasteryState> masteryStates,
    List<Competency> competencies,
  ) {
    final results = <String, MasteryPredictionResult>{};
    for (final c in competencies) {
      results[c.id] = predict(studentId, c.id, masteryStates);
    }
    return results;
  }

  List<MapEntry<String, double>> rankGaps(
    String studentId,
    Map<String, MasteryState> masteryStates,
    List<Competency> competencies, {
    double threshold = 0.8,
  }) {
    final gaps = <MapEntry<String, double>>[];
    for (final c in competencies) {
      final state = masteryStates[c.id];
      final mastery = state?.masteryProb ?? 0.0;
      if (mastery < threshold) {
        gaps.add(MapEntry(c.id, 1.0 - mastery));
      }
    }
    gaps.sort((a, b) => b.value.compareTo(a.value));
    return gaps;
  }

  double computeClassMastery(
    Map<String, Map<String, MasteryState>> classStates,
    String competencyId,
  ) {
    var total = 0.0;
    var count = 0;
    for (final studentStates in classStates.values) {
      final state = studentStates[competencyId];
      if (state != null && state.questionCount > 0) {
        total += state.masteryProb;
        count++;
      }
    }
    return count > 0 ? total / count : 0.0;
  }
}
