import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shikshak_setu/data/models/competency.dart';
import 'package:shikshak_setu/data/models/assessment_question.dart';
import 'package:shikshak_setu/data/models/adaptive_session.dart';
import 'package:shikshak_setu/data/models/teacher_action.dart';
import 'package:shikshak_setu/core/knowledge/competency_graph.dart';
import 'package:shikshak_setu/core/knowledge/competency_graph_provider.dart';
import 'package:shikshak_setu/core/ai/ai_runtime.dart';
import 'package:shikshak_setu/core/ai/intent_classifier.dart';
import 'package:shikshak_setu/agents/assessment/assessment_agent.dart';
import 'package:shikshak_setu/agents/student_modeling/student_modeling_agent.dart';
import 'package:shikshak_setu/agents/teacher_copilot/teacher_copilot_agent.dart';
import 'package:shikshak_setu/agents/orchestrator/intent_parser.dart';
import 'package:shikshak_setu/agents/orchestrator/workflow_planner.dart';
import 'package:shikshak_setu/agents/orchestrator/state_manager.dart';

class OrchestratorResult {
  final String? voiceResponse;
  final String? voiceResponseLocal;
  final bool requiresConfirmation;
  final String? activeWorkflowId;
  final String? errorMessage;
  final Map<String, dynamic>? data;

  const OrchestratorResult({
    this.voiceResponse,
    this.voiceResponseLocal,
    this.requiresConfirmation = false,
    this.activeWorkflowId,
    this.errorMessage,
    this.data,
  });
}

class OrchestratorAgent {
  final IntentParser intentParser;
  final WorkflowPlanner workflowPlanner;
  final StateManager stateManager;
  final AssessmentAgent? assessmentAgent;
  final StudentModelingAgent? studentModelingAgent;
  final TeacherCopilotAgent? teacherCopilotAgent;
  final AiRuntime aiRuntime;
  final CompetencyGraph graph;

  OrchestratorAgent({
    required this.intentParser,
    required this.workflowPlanner,
    required this.stateManager,
    this.assessmentAgent,
    this.studentModelingAgent,
    this.teacherCopilotAgent,
    required this.aiRuntime,
    required this.graph,
  });

  Future<OrchestratorResult> processVoiceInput({
    required String teacherId,
    required String transcript,
    String language = 'mr',
  }) async {
    final intent = intentParser.parse(transcript);

    if (intent.needsDisambiguation &&
        intent.actionType == AgentActionType.unknown) {
      return OrchestratorResult(
        voiceResponse:
            'Sorry, I did not understand. Please try again or select from the menu.',
        voiceResponseLocal:
            'क्षमस्व, समजले नाही. कृपया पुन्हा प्रयत्न करा किंवा मेनूमधून निवडा.',
        requiresConfirmation: false,
        errorMessage: 'unknown_intent',
      );
    }

    if (intent.needsDisambiguation) {
      return OrchestratorResult(
        voiceResponse:
            'Did you want to ${_describeAction(intent.actionType, language)}?',
        voiceResponseLocal: _describeAction(intent.actionType, language),
        requiresConfirmation: true,
        data: {'parsedIntent': intent},
      );
    }

    final action = intent.toAction(DateTime.now());
    stateManager.pushAction(teacherId, action);

    return processAction(
      teacherId: teacherId,
      action: action,
      language: language,
    );
  }

  Future<OrchestratorResult> processAction({
    required String teacherId,
    required TeacherAction action,
    String language = 'mr',
  }) async {
    final parsedIntent = ParsedIntent(
      actionType: action.type,
      confidence: action.confidence,
      extractedParams: action.parameters,
      rawTranscript: action.voiceTranscript ?? '',
    );
    final plan = workflowPlanner.plan(parsedIntent);

    stateManager.setActiveWorkflow(teacherId, plan);
    stateManager.setPhase(teacherId, _phaseForAction(action.type));

    switch (action.type) {
      case AgentActionType.startDiagnosis:
        return _routeDiagnosis(teacherId, action, plan, language);
      case AgentActionType.answerQuestion:
        return _routeAnswer(teacherId, action, plan, language);
      case AgentActionType.confirmGap:
        return _routeConfirmGap(teacherId, action, plan, language);
      case AgentActionType.rejectGap:
        return _routeRejectGap(teacherId, action, plan, language);
      case AgentActionType.requestRemediation:
        return _routeRemediation(teacherId, action, plan, language);
      case AgentActionType.generateScript:
        return _routeScript(teacherId, action, plan, language);
      case AgentActionType.viewReport:
        return _routeReport(teacherId, action, plan, language);
      case AgentActionType.startGroupSession:
        return _routeGroupSession(teacherId, action, plan, language);
      case AgentActionType.unknown:
        return _routeUnknown(teacherId, language);
    }
  }

  Future<OrchestratorResult> _routeDiagnosis(
    String teacherId,
    TeacherAction action,
    WorkflowPlan plan,
    String language,
  ) async {
    stateManager.advanceWorkflow(teacherId);

    final competencyId = action.parameters['competencyId'] as String?;

    if (assessmentAgent == null) {
      return _missingAgentResult('assessment', language);
    }

    if (competencyId == null) {
      return OrchestratorResult(
        voiceResponse: 'Which competency would you like to assess?',
        voiceResponseLocal: 'कोणत्या कौशल्याचे मूल्यमापन करायचे आहे?',
        requiresConfirmation: false,
        data: {'phase': 'selectingCompetency'},
      );
    }

    final planResult = assessmentAgent!.createDiagnosticPlan(competencyId);
    stateManager.setSessionData(teacherId, 'diagnosticPlan', planResult);

    final chain = graph.computeAssessmentPath(competencyId);
    final competencies = chain
        .map((id) => graph.get(id))
        .whereType<Competency>()
        .toList();
    final questions = assessmentAgent!.generateQuestions(competencies);
    stateManager.setSessionData(teacherId, 'generatedQuestions', questions);
    stateManager.setSessionData(teacherId, 'assessmentChain', competencies);

    stateManager.setPhase(teacherId, SessionPhase.awaitingQuestions);

    return OrchestratorResult(
      voiceResponse:
          'Assessment ready for ${competencies.length} competencies with ${questions.length} questions. '
          'Ask the first question to the student.',
      voiceResponseLocal:
          '${competencies.length} कौशल्यांसाठी ${questions.length} प्रश्न तयार आहेत. विद्यार्थ्याला पहिला प्रश्न विचारा.',
      requiresConfirmation: false,
      activeWorkflowId: plan.id,
      data: {
        'plan': planResult,
        'questions': questions,
        'competencies': competencies,
        'phase': 'awaitingQuestions',
      },
    );
  }

  Future<OrchestratorResult> _routeAnswer(
    String teacherId,
    TeacherAction action,
    WorkflowPlan plan,
    String language,
  ) async {
    stateManager.advanceWorkflow(teacherId);

    if (assessmentAgent == null) {
      return _missingAgentResult('assessment', language);
    }

    final response = StudentResponse(
      studentId: action.parameters['studentId'] as String? ?? 'unknown',
      questionId: action.parameters['questionId'] as String? ?? '',
      selectedOption: action.parameters['selectedOption'] as String?,
      spokenAnswer: action.voiceTranscript,
      correct: action.parameters['correct'] as bool? ?? false,
      timestamp: action.timestamp,
    );

    final questions =
        stateManager.getSessionData(teacherId, 'generatedQuestions')
            as List<AssessmentQuestion>?;
    final competencies =
        stateManager.getSessionData(teacherId, 'assessmentChain')
            as List<Competency>?;

    if (questions == null || competencies == null) {
      return OrchestratorResult(
        voiceResponse:
            'No active assessment session. Please start a diagnosis first.',
        voiceResponseLocal:
            'कोणतेही सक्रिय मूल्यमापन सत्र नाही. कृपया प्रथम निदान सुरू करा.',
        requiresConfirmation: false,
        errorMessage: 'no_active_session',
      );
    }

    final graded = assessmentAgent!.gradeResponse(
      questions.isNotEmpty ? questions.first : questions.last,
      response,
    );

    final currentState = MasteryState(
      studentId: response.studentId,
      competencyId: action.parameters['competencyId'] as String? ?? '',
      masteryProb: 0.5,
      lastUpdated: action.timestamp,
    );
    final updatedState = assessmentAgent!.updateMastery(currentState, response);

    stateManager.setSessionData(teacherId, 'lastMasteryState', updatedState);

    final shouldStop = assessmentAgent!.shouldStop(updatedState, 3, 10);
    if (shouldStop) {
      final relevantCompetencies = competencies;
      final gaps = assessmentAgent!.detectGaps({
        updatedState.competencyId: updatedState,
      }, relevantCompetencies);

      for (final gap in gaps) {
        stateManager.addToConfirmationQueue(
          ConfirmationItem(
            id: 'gap_${gap.competencyId}_${DateTime.now().millisecondsSinceEpoch}',
            studentId: response.studentId,
            studentName:
                action.parameters['studentName'] as String? ?? 'Student',
            competencyId: gap.competencyId,
            competencyName: gap.competencyId,
            severity: gap.severity,
            aiConfidence: 1.0 - gap.severity,
            detectedAt: DateTime.now(),
          ),
        );
      }

      stateManager.setPhase(teacherId, SessionPhase.reviewingGaps);

      return OrchestratorResult(
        voiceResponse:
            'Assessment complete. ${gaps.length} learning gaps detected. '
            'Please review and confirm.',
        voiceResponseLocal:
            'मूल्यमापन पूर्ण. ${gaps.length} शिक्षण अंतर आढळले. कृपया पुनरावलोकन करा आणि पुष्टी करा.',
        requiresConfirmation: gaps.isNotEmpty,
        activeWorkflowId: plan.id,
        data: {
          'graded': graded,
          'masteryState': updatedState,
          'gaps': gaps,
          'phase': 'reviewingGaps',
        },
      );
    }

    return OrchestratorResult(
      voiceResponse: 'Got it. Continue with the next question.',
      voiceResponseLocal: 'समजले. पुढील प्रश्नासह सुरू ठेवा.',
      requiresConfirmation: false,
      activeWorkflowId: plan.id,
      data: {
        'graded': graded,
        'masteryState': updatedState,
        'phase': 'awaitingAnswer',
      },
    );
  }

  Future<OrchestratorResult> _routeConfirmGap(
    String teacherId,
    TeacherAction action,
    WorkflowPlan plan,
    String language,
  ) async {
    stateManager.advanceWorkflow(teacherId);

    final competencyId = action.parameters['competencyId'] as String?;
    final studentId = action.parameters['studentId'] as String?;

    if (competencyId != null) {
      stateManager.resolveConfirmation('gap_${competencyId}_', true);
      studentModelingAgent?.confirmGap(studentId ?? '', competencyId, true);
    }

    stateManager.setPhase(teacherId, SessionPhase.confirmingGaps);

    return OrchestratorResult(
      voiceResponse: 'Gap confirmed. Updating student model.',
      voiceResponseLocal:
          'अंतराची पुष्टी झाली. विद्यार्थी मॉडेल अपडेट करत आहे.',
      requiresConfirmation: false,
      activeWorkflowId: plan.id,
      data: {'confirmed': true, 'competencyId': competencyId},
    );
  }

  Future<OrchestratorResult> _routeRejectGap(
    String teacherId,
    TeacherAction action,
    WorkflowPlan plan,
    String language,
  ) async {
    stateManager.advanceWorkflow(teacherId);

    final competencyId = action.parameters['competencyId'] as String?;
    final studentId = action.parameters['studentId'] as String?;

    if (competencyId != null) {
      stateManager.resolveConfirmation('gap_${competencyId}_', false);
      studentModelingAgent?.confirmGap(studentId ?? '', competencyId, false);
    }

    return OrchestratorResult(
      voiceResponse: 'Gap rejected. Reassessing student state.',
      voiceResponseLocal:
          'अंतर नाकारले. विद्यार्थी स्थितीचे पुनर्मूल्यांकन करत आहे.',
      requiresConfirmation: false,
      activeWorkflowId: plan.id,
      data: {'confirmed': false, 'competencyId': competencyId},
    );
  }

  Future<OrchestratorResult> _routeRemediation(
    String teacherId,
    TeacherAction action,
    WorkflowPlan plan,
    String language,
  ) async {
    stateManager.advanceWorkflow(teacherId);

    if (teacherCopilotAgent == null) {
      return _missingAgentResult('teacher_copilot', language);
    }

    final copilotResult = await teacherCopilotAgent!.handleAction(action);

    stateManager.setPhase(teacherId, SessionPhase.viewingRemediation);

    return OrchestratorResult(
      voiceResponse: copilotResult.voiceResponse?.text,
      voiceResponseLocal: copilotResult.voiceResponse?.textLocal,
      requiresConfirmation:
          copilotResult.voiceResponse?.requiresConfirmation ?? false,
      activeWorkflowId: plan.id,
      data: {'remediationPlan': copilotResult.remediationPlan},
    );
  }

  Future<OrchestratorResult> _routeScript(
    String teacherId,
    TeacherAction action,
    WorkflowPlan plan,
    String language,
  ) async {
    stateManager.advanceWorkflow(teacherId);

    if (teacherCopilotAgent == null) {
      return _missingAgentResult('teacher_copilot', language);
    }

    final copilotResult = await teacherCopilotAgent!.handleAction(action);

    return OrchestratorResult(
      voiceResponse: copilotResult.voiceResponse?.text,
      voiceResponseLocal: copilotResult.voiceResponse?.textLocal,
      requiresConfirmation: false,
      activeWorkflowId: plan.id,
      data: {'teachingScript': copilotResult.teachingScript},
    );
  }

  Future<OrchestratorResult> _routeReport(
    String teacherId,
    TeacherAction action,
    WorkflowPlan plan,
    String language,
  ) async {
    stateManager.advanceWorkflow(teacherId);

    if (teacherCopilotAgent == null) {
      return _missingAgentResult('teacher_copilot', language);
    }

    final students = studentModelingAgent?.profileStore;

    final className = action.parameters['className'] as String? ?? 'Class';

    if (students != null) {
      final copilotResult = await teacherCopilotAgent!.summarizeClassGaps(
        className: className,
        students: {
          for (final s in students.getStudentsByTeacher(teacherId)) s.id: s,
        },
        allGaps: students.allLearningGaps,
        allMastery: students.allMasteryStates,
        language: language,
      );

      stateManager.setPhase(teacherId, SessionPhase.viewingReport);

      return OrchestratorResult(
        voiceResponse: copilotResult.voiceResponse?.text,
        voiceResponseLocal: copilotResult.voiceResponse?.textLocal,
        requiresConfirmation:
            copilotResult.voiceResponse?.requiresConfirmation ?? false,
        activeWorkflowId: plan.id,
        data: {'classSummary': copilotResult.classSummary},
      );
    }

    return OrchestratorResult(
      voiceResponse: 'Generating diagnostic report for $className.',
      voiceResponseLocal: '$className साठी निदान अहवाल तयार करत आहे.',
      requiresConfirmation: false,
      activeWorkflowId: plan.id,
    );
  }

  Future<OrchestratorResult> _routeGroupSession(
    String teacherId,
    TeacherAction action,
    WorkflowPlan plan,
    String language,
  ) async {
    stateManager.advanceWorkflow(teacherId);

    if (studentModelingAgent == null) {
      return _missingAgentResult('student_modeling', language);
    }

    stateManager.setPhase(teacherId, SessionPhase.groupSession);

    return OrchestratorResult(
      voiceResponse: 'Ready for group session. Select students to group.',
      voiceResponseLocal: 'गट सत्रासाठी सज्ज. गट करण्यासाठी विद्यार्थी निवडा.',
      requiresConfirmation: false,
      activeWorkflowId: plan.id,
    );
  }

  Future<OrchestratorResult> _routeUnknown(
    String teacherId,
    String language,
  ) async {
    return OrchestratorResult(
      voiceResponse: 'I did not understand that request. Please try again.',
      voiceResponseLocal: 'ती विनंती समजली नाही. कृपया पुन्हा प्रयत्न करा.',
      requiresConfirmation: false,
      errorMessage: 'unknown_action',
    );
  }

  Future<OrchestratorResult> _missingAgentResult(
    String agentName,
    String language,
  ) async {
    return OrchestratorResult(
      voiceResponse: '$agentName agent is not available.',
      voiceResponseLocal: '$agentName एजंट उपलब्ध नाही.',
      requiresConfirmation: false,
      errorMessage: '${agentName}_agent_unavailable',
    );
  }

  String _describeAction(AgentActionType type, String language) {
    final isMr = language == 'mr';
    switch (type) {
      case AgentActionType.startDiagnosis:
        return isMr ? 'निदान सुरू करा' : 'start a diagnosis';
      case AgentActionType.answerQuestion:
        return isMr ? 'प्रश्नाचे उत्तर द्या' : 'answer a question';
      case AgentActionType.confirmGap:
        return isMr ? 'अंतराची पुष्टी करा' : 'confirm a gap';
      case AgentActionType.rejectGap:
        return isMr ? 'अंतर नाकारा' : 'reject a gap';
      case AgentActionType.requestRemediation:
        return isMr ? 'उपचारात्मक मदत घ्या' : 'request remediation';
      case AgentActionType.generateScript:
        return isMr
            ? 'अध्यापन स्क्रिप्ट तयार करा'
            : 'generate a teaching script';
      case AgentActionType.viewReport:
        return isMr ? 'अहवाल पहा' : 'view a report';
      case AgentActionType.startGroupSession:
        return isMr ? 'गट सत्र सुरू करा' : 'start a group session';
      case AgentActionType.unknown:
        return isMr ? 'मदत घ्या' : 'get help';
    }
  }

  SessionPhase _phaseForAction(AgentActionType type) {
    switch (type) {
      case AgentActionType.startDiagnosis:
        return SessionPhase.selectingCompetency;
      case AgentActionType.answerQuestion:
        return SessionPhase.inProgress;
      case AgentActionType.confirmGap:
      case AgentActionType.rejectGap:
        return SessionPhase.confirmingGaps;
      case AgentActionType.requestRemediation:
        return SessionPhase.viewingRemediation;
      case AgentActionType.generateScript:
        return SessionPhase.inProgress;
      case AgentActionType.viewReport:
        return SessionPhase.viewingReport;
      case AgentActionType.startGroupSession:
        return SessionPhase.groupSession;
      case AgentActionType.unknown:
        return SessionPhase.idle;
    }
  }
}

final orchestratorAgentProvider = Provider<OrchestratorAgent>((ref) {
  final graph =
      ref.watch(competencyGraphProvider).valueOrNull ?? CompetencyGraph();
  return OrchestratorAgent(
    intentParser: IntentParser(classifier: IntentClassifier()),
    workflowPlanner: WorkflowPlanner(),
    stateManager: StateManager(),
    assessmentAgent: ref.watch(assessmentAgentProvider),
    studentModelingAgent: ref.watch(studentModelingAgentProvider),
    teacherCopilotAgent: ref.watch(teacherCopilotAgentProvider),
    aiRuntime: ref.watch(aiRuntimeProvider),
    graph: graph,
  );
});
