import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shikshak_setu/data/models/competency.dart';
import 'package:shikshak_setu/data/models/assessment_question.dart';
import 'package:shikshak_setu/data/models/adaptive_session.dart';
import 'package:shikshak_setu/data/models/student_profile.dart';
import 'package:shikshak_setu/core/knowledge/competency_graph.dart';
import 'package:shikshak_setu/core/knowledge/competency_graph_provider.dart';
import 'package:shikshak_setu/core/knowledge/vector_store.dart';
import 'package:shikshak_setu/agents/assessment/path_planner.dart';
import 'package:shikshak_setu/agents/assessment/question_generator.dart';
import 'package:shikshak_setu/agents/assessment/grader.dart';
import 'package:shikshak_setu/agents/assessment/mastery_evaluator.dart';

class AssessmentResult {
  final AdaptiveSession session;
  final MasteryState finalState;
  final List<LearningGap> gapsDetected;
  final Map<String, double> competencyBreakdown;
  final String summary;

  const AssessmentResult({
    required this.session,
    required this.finalState,
    required this.gapsDetected,
    required this.competencyBreakdown,
    required this.summary,
  });
}

class AssessmentAgent {
  final PathPlanner pathPlanner;
  final QuestionGenerator questionGenerator;
  final Grader grader;
  final MasteryEvaluator masteryEvaluator;
  final CompetencyGraph graph;
  final VectorStore vectorStore;

  AssessmentAgent({
    required this.pathPlanner,
    required this.questionGenerator,
    required this.grader,
    required this.masteryEvaluator,
    required this.graph,
    required this.vectorStore,
  });

  DiagnosticPlan createDiagnosticPlan(String competencyId) {
    return pathPlanner.planForCompetency(competencyId);
  }

  List<AssessmentQuestion> generateQuestions(
    List<Competency> chain, {
    int perCompetency = 3,
  }) {
    return questionGenerator.generateForChain(
      chain,
      perCompetency: perCompetency,
    );
  }

  GradingResult gradeResponse(
    AssessmentQuestion question,
    StudentResponse response,
  ) {
    return grader.gradeResponse(question, response);
  }

  MasteryState updateMastery(
    MasteryState currentState,
    StudentResponse response,
  ) {
    return masteryEvaluator.evaluateAndUpdate(currentState, response);
  }

  bool shouldStop(MasteryState state, int minQuestions, int maxQuestions) {
    return masteryEvaluator.shouldStopDiagnosis(
      state,
      minQuestions,
      maxQuestions,
    );
  }

  String findNextCompetency(String targetId, Map<String, MasteryState> states) {
    return pathPlanner.findNextCompetency(targetId, states);
  }

  List<LearningGap> detectGaps(
    Map<String, MasteryState> masteryStates,
    List<Competency> relevantCompetencies,
  ) {
    final gaps = <LearningGap>[];
    final now = DateTime.now();
    for (final c in relevantCompetencies) {
      final state = masteryStates[c.id];
      if (state == null || state.masteryProb < 0.8) {
        gaps.add(
          LearningGap(
            studentId: '',
            competencyId: c.id,
            gapType: state == null ? 'not_assessed' : 'below_threshold',
            severity: state == null ? 1.0 : 1.0 - state.masteryProb,
            teacherConfidence: 0.0,
            confirmedByTeacher: false,
            detectedAt: now,
          ),
        );
      }
    }
    gaps.sort((a, b) => b.severity.compareTo(a.severity));
    return gaps;
  }

  AssessmentResult runFullDiagnosis({
    required String studentId,
    required String teacherId,
    required String targetCompetencyId,
    required List<Competency> assessmentChain,
    required List<AssessmentQuestion> questions,
    required List<StudentResponse> responses,
  }) {
    final now = DateTime.now();
    final chainWithTarget = assessmentChain;

    final competencyBreakdown = grader.competencyBreakdown(
      questions,
      responses,
    );
    final relevantCompetencies = assessmentChain;

    final targetState = MasteryState(
      studentId: studentId,
      competencyId: targetCompetencyId,
      masteryProb: 0.0,
      lastUpdated: now,
    );
    var currentState = targetState;
    for (final response in responses) {
      currentState = updateMastery(currentState, response);
    }

    final gaps = detectGaps({
      targetCompetencyId: currentState,
    }, relevantCompetencies);

    final session = AdaptiveSession(
      id: 'session_${DateTime.now().millisecondsSinceEpoch}',
      teacherId: teacherId,
      studentId: studentId,
      targetCompetencyId: targetCompetencyId,
      status: SessionStatus.completed,
      visitedCompetencyIds: chainWithTarget.map((c) => c.id).toList(),
      responses: responses,
      startedAt: now.subtract(const Duration(minutes: 5)),
      completedAt: now,
    );

    final summary = _generateSummary(currentState, gaps);

    return AssessmentResult(
      session: session,
      finalState: currentState,
      gapsDetected: gaps,
      competencyBreakdown: competencyBreakdown,
      summary: summary,
    );
  }

  String _generateSummary(MasteryState state, List<LearningGap> gaps) {
    final masteryPct = (state.masteryProb * 100).toStringAsFixed(0);
    if (gaps.isEmpty) {
      return 'विद्यार्थ्याने हे कौशल्य पारंगत केले आहे. ($masteryPct% निपुणता)';
    }
    final gapNames = gaps.take(3).map((g) => g.competencyId).join(', ');
    return '${gaps.length} अंतर आढळले. $masteryPct% निपुणता. मुख्य अंतर: $gapNames';
  }
}

final assessmentAgentProvider = Provider<AssessmentAgent>((ref) {
  final graph =
      ref.watch(competencyGraphProvider).valueOrNull ?? CompetencyGraph();
  return AssessmentAgent(
    pathPlanner: PathPlanner(graph),
    questionGenerator: QuestionGenerator(),
    grader: Grader(),
    masteryEvaluator: MasteryEvaluator(),
    graph: graph,
    vectorStore: VectorStore(),
  );
});
