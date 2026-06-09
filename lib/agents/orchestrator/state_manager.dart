import 'package:shikshak_setu/data/models/teacher_action.dart';
import 'package:shikshak_setu/data/models/adaptive_session.dart';
import 'package:shikshak_setu/data/models/student_profile.dart';
import 'package:shikshak_setu/agents/orchestrator/workflow_planner.dart';

enum SessionPhase {
  idle,
  selectingCompetency,
  awaitingQuestions,
  inProgress,
  reviewingGaps,
  confirmingGaps,
  viewingRemediation,
  viewingReport,
  groupSession,
}

class ConfirmationItem {
  final String id;
  final String studentId;
  final String studentName;
  final String competencyId;
  final String competencyName;
  final double severity;
  final double aiConfidence;
  final DateTime detectedAt;
  bool confirmed;
  DateTime? resolvedAt;

  ConfirmationItem({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.competencyId,
    required this.competencyName,
    required this.severity,
    required this.aiConfidence,
    required this.detectedAt,
    this.confirmed = false,
    this.resolvedAt,
  });
}

class TeacherSessionState {
  final String teacherId;
  SessionPhase phase;
  AdaptiveSession? currentSession;
  WorkflowPlan? activeWorkflow;
  WorkflowStep? currentStep;
  List<ConfirmationItem> confirmationQueue;
  List<TeacherAction> actionHistory;
  Map<String, dynamic> sessionData;

  TeacherSessionState({
    required this.teacherId,
    this.phase = SessionPhase.idle,
    this.currentSession,
    this.activeWorkflow,
    this.currentStep,
    this.confirmationQueue = const [],
    this.actionHistory = const [],
    this.sessionData = const {},
  });
}

class StateManager {
  final Map<String, TeacherSessionState> _teacherStates = {};
  final List<ConfirmationItem> _globalConfirmationQueue = [];

  TeacherSessionState getOrCreate(String teacherId) {
    if (!_teacherStates.containsKey(teacherId)) {
      _teacherStates[teacherId] = TeacherSessionState(teacherId: teacherId);
    }
    return _teacherStates[teacherId]!;
  }

  TeacherSessionState? getState(String teacherId) => _teacherStates[teacherId];

  void setPhase(String teacherId, SessionPhase phase) {
    getOrCreate(teacherId).phase = phase;
  }

  void setActiveWorkflow(String teacherId, WorkflowPlan plan) {
    final state = getOrCreate(teacherId);
    state.activeWorkflow = plan;
    state.currentStep = plan.steps.isNotEmpty ? plan.steps.first : null;
  }

  void advanceWorkflow(String teacherId) {
    final state = getOrCreate(teacherId);
    final workflow = state.activeWorkflow;
    if (workflow == null) return;
    final currentIdx = workflow.steps.indexOf(
      state.currentStep ?? WorkflowStep.idle,
    );
    if (currentIdx < workflow.steps.length - 1) {
      state.currentStep = workflow.steps[currentIdx + 1];
    } else {
      state.currentStep = WorkflowStep.completed;
    }
  }

  void completeWorkflow(String teacherId) {
    final state = getOrCreate(teacherId);
    state.activeWorkflow = null;
    state.currentStep = null;
  }

  void pushAction(String teacherId, TeacherAction action) {
    final state = getOrCreate(teacherId);
    state.actionHistory = [...state.actionHistory, action];
  }

  void addToConfirmationQueue(ConfirmationItem item) {
    _globalConfirmationQueue.add(item);
    final state = _teacherStates[item.studentId];
    if (state != null) {
      state.confirmationQueue = [...state.confirmationQueue, item];
    }
  }

  void resolveConfirmation(String itemId, bool confirmed) {
    final item = _globalConfirmationQueue
        .where((i) => i.id == itemId)
        .firstOrNull;
    if (item == null) return;
    item.confirmed = confirmed;
    item.resolvedAt = DateTime.now();

    for (final state in _teacherStates.values) {
      final idx = state.confirmationQueue.indexWhere((i) => i.id == itemId);
      if (idx >= 0) {
        final updated = [...state.confirmationQueue];
        updated[idx] = item;
        state.confirmationQueue = updated;
      }
    }
  }

  List<ConfirmationItem> get pendingConfirmations =>
      _globalConfirmationQueue.where((i) => !i.confirmed).toList();

  List<ConfirmationItem> getConfirmedItems() =>
      _globalConfirmationQueue.where((i) => i.confirmed).toList();

  int get pendingCount =>
      _globalConfirmationQueue.where((i) => !i.confirmed).length;

  void setSessionData(String teacherId, String key, dynamic value) {
    final state = getOrCreate(teacherId);
    state.sessionData = {...state.sessionData, key: value};
  }

  dynamic getSessionData(String teacherId, String key) {
    return _teacherStates[teacherId]?.sessionData[key];
  }

  void clearSession(String teacherId) {
    _teacherStates.remove(teacherId);
  }

  void clearAll() {
    _teacherStates.clear();
    _globalConfirmationQueue.clear();
  }
}
