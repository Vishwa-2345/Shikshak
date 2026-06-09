import 'package:shikshak_setu/data/models/teacher_action.dart';
import 'package:shikshak_setu/agents/orchestrator/intent_parser.dart';

enum WorkflowStep {
  idle,
  classifying,
  planningDiagnosis,
  generatingQuestions,
  awaitingAnswer,
  grading,
  updatingMastery,
  checkingStop,
  detectingGaps,
  confirmingGaps,
  generatingRemediation,
  generatingScript,
  generatingReport,
  groupingStudents,
  groupSession,
  completed,
  failed,
}

class WorkflowPlan {
  final String id;
  final AgentActionType actionType;
  final List<WorkflowStep> steps;
  final Map<String, dynamic> parameters;
  final String? targetAgentId;
  final bool requiresConfirmation;
  final int estimatedSteps;

  const WorkflowPlan({
    required this.id,
    required this.actionType,
    required this.steps,
    this.parameters = const {},
    this.targetAgentId,
    this.requiresConfirmation = false,
    this.estimatedSteps = 1,
  });
}

class WorkflowPlanner {
  const WorkflowPlanner();

  WorkflowPlan plan(ParsedIntent intent) {
    switch (intent.actionType) {
      case AgentActionType.startDiagnosis:
        return _planDiagnosis(intent);
      case AgentActionType.answerQuestion:
        return _planAnswer(intent);
      case AgentActionType.confirmGap:
        return _planConfirmGap(intent);
      case AgentActionType.rejectGap:
        return _planRejectGap(intent);
      case AgentActionType.requestRemediation:
        return _planRemediation(intent);
      case AgentActionType.generateScript:
        return _planScript(intent);
      case AgentActionType.viewReport:
        return _planReport(intent);
      case AgentActionType.startGroupSession:
        return _planGroupSession(intent);
      case AgentActionType.unknown:
        return _planUnknown(intent);
    }
  }

  WorkflowPlan _planDiagnosis(ParsedIntent intent) {
    return WorkflowPlan(
      id: 'diag_${DateTime.now().millisecondsSinceEpoch}',
      actionType: AgentActionType.startDiagnosis,
      targetAgentId: 'assessment_agent',
      steps: [
        WorkflowStep.planningDiagnosis,
        WorkflowStep.generatingQuestions,
        WorkflowStep.awaitingAnswer,
        WorkflowStep.grading,
        WorkflowStep.updatingMastery,
        WorkflowStep.checkingStop,
        WorkflowStep.detectingGaps,
        WorkflowStep.confirmingGaps,
        WorkflowStep.completed,
      ],
      parameters: intent.extractedParams,
      requiresConfirmation: false,
      estimatedSteps: 7,
    );
  }

  WorkflowPlan _planAnswer(ParsedIntent intent) {
    return WorkflowPlan(
      id: 'ans_${DateTime.now().millisecondsSinceEpoch}',
      actionType: AgentActionType.answerQuestion,
      targetAgentId: 'assessment_agent',
      steps: [
        WorkflowStep.grading,
        WorkflowStep.updatingMastery,
        WorkflowStep.checkingStop,
        WorkflowStep.detectingGaps,
        WorkflowStep.completed,
      ],
      parameters: intent.extractedParams,
      estimatedSteps: 4,
    );
  }

  WorkflowPlan _planConfirmGap(ParsedIntent intent) {
    return WorkflowPlan(
      id: 'cfg_${DateTime.now().millisecondsSinceEpoch}',
      actionType: AgentActionType.confirmGap,
      targetAgentId: 'student_modeling_agent',
      steps: [WorkflowStep.confirmingGaps, WorkflowStep.completed],
      parameters: intent.extractedParams,
      requiresConfirmation: false,
      estimatedSteps: 1,
    );
  }

  WorkflowPlan _planRejectGap(ParsedIntent intent) {
    return WorkflowPlan(
      id: 'rjg_${DateTime.now().millisecondsSinceEpoch}',
      actionType: AgentActionType.rejectGap,
      targetAgentId: 'student_modeling_agent',
      steps: [WorkflowStep.confirmingGaps, WorkflowStep.completed],
      parameters: intent.extractedParams,
      estimatedSteps: 1,
    );
  }

  WorkflowPlan _planRemediation(ParsedIntent intent) {
    return WorkflowPlan(
      id: 'rem_${DateTime.now().millisecondsSinceEpoch}',
      actionType: AgentActionType.requestRemediation,
      targetAgentId: 'teacher_copilot_agent',
      steps: [WorkflowStep.generatingRemediation, WorkflowStep.completed],
      parameters: intent.extractedParams,
      requiresConfirmation: false,
      estimatedSteps: 1,
    );
  }

  WorkflowPlan _planScript(ParsedIntent intent) {
    return WorkflowPlan(
      id: 'scr_${DateTime.now().millisecondsSinceEpoch}',
      actionType: AgentActionType.generateScript,
      targetAgentId: 'teacher_copilot_agent',
      steps: [WorkflowStep.generatingScript, WorkflowStep.completed],
      parameters: intent.extractedParams,
      estimatedSteps: 1,
    );
  }

  WorkflowPlan _planReport(ParsedIntent intent) {
    return WorkflowPlan(
      id: 'rpt_${DateTime.now().millisecondsSinceEpoch}',
      actionType: AgentActionType.viewReport,
      targetAgentId: 'teacher_copilot_agent',
      steps: [WorkflowStep.generatingReport, WorkflowStep.completed],
      parameters: intent.extractedParams,
      estimatedSteps: 1,
    );
  }

  WorkflowPlan _planGroupSession(ParsedIntent intent) {
    return WorkflowPlan(
      id: 'grp_${DateTime.now().millisecondsSinceEpoch}',
      actionType: AgentActionType.startGroupSession,
      targetAgentId: 'student_modeling_agent',
      steps: [
        WorkflowStep.groupingStudents,
        WorkflowStep.groupSession,
        WorkflowStep.completed,
      ],
      parameters: intent.extractedParams,
      requiresConfirmation: true,
      estimatedSteps: 2,
    );
  }

  WorkflowPlan _planUnknown(ParsedIntent intent) {
    return WorkflowPlan(
      id: 'unk_${DateTime.now().millisecondsSinceEpoch}',
      actionType: AgentActionType.unknown,
      targetAgentId: null,
      steps: [WorkflowStep.failed],
      parameters: intent.extractedParams,
      estimatedSteps: 0,
    );
  }
}

class DelegatedIntent {
  final ParsedIntent intent;
  final WorkflowPlan plan;

  const DelegatedIntent({required this.intent, required this.plan});
}
