import 'package:shikshak_setu/data/models/competency.dart';
import 'package:shikshak_setu/data/models/assessment_question.dart';
import 'package:shikshak_setu/data/models/adaptive_session.dart';
import 'package:shikshak_setu/core/knowledge/competency_graph.dart';

class DiagnosticPlan {
  final Competency target;
  final List<Competency> prerequisiteChain;
  final int estimatedQuestionCount;
  final List<String> stages;

  const DiagnosticPlan({
    required this.target,
    required this.prerequisiteChain,
    required this.estimatedQuestionCount,
    required this.stages,
  });
}

class PathPlanner {
  final CompetencyGraph graph;

  PathPlanner(this.graph);

  DiagnosticPlan planForCompetency(
    String targetId, {
    int questionsPerCompetency = 3,
  }) {
    final target = graph.get(targetId);
    if (target == null) {
      throw ArgumentError('Competency not found: $targetId');
    }
    final prereqChain = computePrerequisiteChain(targetId);
    final allCompetencies = prereqChain + [target];

    final stages = <String>[];
    for (final c in allCompetencies) {
      final prereqs = graph.prerequisites(c).map((p) => p.title).join(', ');
      final stageDesc = prereqs.isNotEmpty
          ? '${c.title} (prereqs: $prereqs)'
          : c.title;
      stages.add(stageDesc);
    }

    return DiagnosticPlan(
      target: target,
      prerequisiteChain: prereqChain,
      estimatedQuestionCount: allCompetencies.length * questionsPerCompetency,
      stages: stages,
    );
  }

  List<Competency> computePrerequisiteChain(String targetId) {
    final path = graph.computeAssessmentPath(targetId);
    return path
        .where((id) => id != targetId)
        .map((id) => graph.get(id))
        .where((c) => c != null)
        .cast<Competency>()
        .toList();
  }

  String findNextCompetency(
    String targetId,
    Map<String, MasteryState> masteryStates, {
    double masteryThreshold = 0.8,
  }) {
    final path = graph.computeAssessmentPath(targetId);
    for (final id in path) {
      final state = masteryStates[id];
      if (state == null || state.masteryProb < masteryThreshold) {
        return id;
      }
    }
    return targetId;
  }

  List<Competency> determineBranchTargets(Competency current) {
    final dependents = graph.dependents(current);
    return dependents.where((d) => d.grade == current.grade).toList()
      ..sort((a, b) => a.difficulty.compareTo(b.difficulty));
  }

  List<Competency> identifyGapsAcrossClass(
    Map<String, List<MasteryState>> classMasteryStates, {
    String? subject,
    String? grade,
    double threshold = 0.8,
  }) {
    final allCompetencies = subject != null && grade != null
        ? graph.getBySubjectAndGrade(subject, grade)
        : graph.all;

    final gapCounts = <String, int>{};
    for (final studentStates in classMasteryStates.values) {
      final mastered = studentStates
          .where((s) => s.masteryProb >= threshold)
          .map((s) => s.competencyId)
          .toSet();
      for (final c in allCompetencies) {
        if (!mastered.contains(c.id)) {
          gapCounts[c.id] = (gapCounts[c.id] ?? 0) + 1;
        }
      }
    }

    gapCounts.removeWhere((_, count) => count == 0);
    final sorted = gapCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sorted
        .map((e) => graph.get(e.key))
        .where((c) => c != null)
        .cast<Competency>()
        .toList();
  }
}
