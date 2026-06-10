import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shikshak_setu/data/models/competency.dart';
import 'package:shikshak_setu/data/models/adaptive_session.dart';
import 'package:shikshak_setu/data/models/student_profile.dart';
import 'package:shikshak_setu/data/models/teacher_action.dart';
import 'package:shikshak_setu/core/knowledge/competency_graph.dart';
import 'package:shikshak_setu/core/knowledge/competency_graph_provider.dart';
import 'package:shikshak_setu/core/ai/teacher_llm.dart';
import 'package:shikshak_setu/agents/teacher_copilot/gap_summarizer.dart';
import 'package:shikshak_setu/agents/teacher_copilot/remediation_matcher.dart';
import 'package:shikshak_setu/agents/teacher_copilot/script_generator.dart';
import 'package:shikshak_setu/agents/teacher_copilot/voice_responder.dart';

class TeacherCopilotResult {
  final VoiceResponse? voiceResponse;
  final StudentGapSummary? studentSummary;
  final ClassGapSummary? classSummary;
  final RemediationPlan? remediationPlan;
  final ClassRemediationPlan? classRemediationPlan;
  final TeachingScript? teachingScript;
  final String? errorMessage;

  const TeacherCopilotResult({
    this.voiceResponse,
    this.studentSummary,
    this.classSummary,
    this.remediationPlan,
    this.classRemediationPlan,
    this.teachingScript,
    this.errorMessage,
  });
}

class TeacherCopilotAgent {
  final GapSummarizer gapSummarizer;
  final RemediationMatcher remediationMatcher;
  final ScriptGenerator scriptGenerator;
  final VoiceResponder voiceResponder;
  final CompetencyGraph graph;
  final TeacherLlm teacherLlm;

  TeacherCopilotAgent({
    required this.gapSummarizer,
    required this.remediationMatcher,
    required this.scriptGenerator,
    required this.voiceResponder,
    required this.graph,
    required this.teacherLlm,
  });

  Future<TeacherCopilotResult> handleAction(TeacherAction action) async {
    switch (action.type) {
      case AgentActionType.requestRemediation:
        return _handleRemediationRequest(action.parameters);
      case AgentActionType.generateScript:
        return _handleScriptGeneration(action.parameters);
      case AgentActionType.viewReport:
        return _handleClassReport(action.parameters);
      case AgentActionType.confirmGap:
        return _handleGapConfirmation(action.parameters);
      case AgentActionType.rejectGap:
        return _handleGapRejection(action.parameters);
      case AgentActionType.startDiagnosis:
        return _handleDiagnosisRequest(action.parameters);
      case AgentActionType.startGroupSession:
        return _handleGroupSession(action.parameters);
      case AgentActionType.answerQuestion:
        return const TeacherCopilotResult(
          voiceResponse: VoiceResponse(
            text: 'Processing your answer. Continuing assessment.',
            textLocal:
                'तुमच्या उत्तरावर प्रक्रिया करत आहे. मूल्यमापन सुरू आहे.',
            estimatedDurationSeconds: 3,
          ),
        );
      case AgentActionType.unknown:
        return const TeacherCopilotResult(
          voiceResponse: VoiceResponse(
            text: 'Sorry, I did not understand that request. Please try again.',
            textLocal:
                'क्षमस्व, तुमची विनंती समजली नाही. कृपया पुन्हा प्रयत्न करा.',
            estimatedDurationSeconds: 4,
          ),
        );
    }
  }

  Future<TeacherCopilotResult> summarizeStudentGaps({
    required String studentId,
    required String studentName,
    required List<LearningGap> gaps,
    required Map<String, MasteryState> masteryStates,
    String language = 'mr',
  }) async {
    final summary = gapSummarizer.summarizeStudentGaps(
      studentId: studentId,
      studentName: studentName,
      gaps: gaps,
      masteryStates: masteryStates,
    );

    final voiceResp = voiceResponder.respondToGapSummary(
      summary,
      language: language,
    );

    return TeacherCopilotResult(
      voiceResponse: voiceResp,
      studentSummary: summary,
    );
  }

  Future<TeacherCopilotResult> summarizeClassGaps({
    required String className,
    required Map<String, StudentProfile> students,
    required Map<String, List<LearningGap>> allGaps,
    required Map<String, List<MasteryState>> allMastery,
    String language = 'mr',
  }) async {
    final summary = gapSummarizer.summarizeClassGaps(
      className: className,
      students: students,
      allGaps: allGaps,
      allMastery: allMastery,
    );

    final voiceResp = voiceResponder.respondToClassSummary(
      summary,
      language: language,
    );

    return TeacherCopilotResult(
      voiceResponse: voiceResp,
      classSummary: summary,
    );
  }

  Future<TeacherCopilotResult> generateRemediationPlan({
    required String studentId,
    required String studentName,
    required LearningGap gap,
    required Competency competency,
    String language = 'mr',
  }) async {
    final plan = await remediationMatcher.matchForGap(
      studentId: studentId,
      studentName: studentName,
      gap: gap,
      competency: competency,
      language: language,
    );

    final voiceResp = voiceResponder.respondToRemediationPlan(
      plan,
      language: language,
    );

    return TeacherCopilotResult(
      voiceResponse: voiceResp,
      remediationPlan: plan,
    );
  }

  Future<TeacherCopilotResult> generateTeachingScript({
    required Competency competency,
    required List<LearningGap> gaps,
    ScriptFormat format = ScriptFormat.detailed,
    String language = 'mr',
  }) async {
    final script = await scriptGenerator.generateForCompetency(
      competency: competency,
      gaps: gaps,
      format: format,
      language: language,
    );

    final voiceResp = voiceResponder.respondToScript(
      script,
      language: language,
    );

    return TeacherCopilotResult(
      voiceResponse: voiceResp,
      teachingScript: script,
    );
  }

  Future<TeacherCopilotResult> generateDiagnosticReport({
    required String className,
    required int studentCount,
    required List<String> topGaps,
    String language = 'mr',
  }) async {
    final llmResult = await teacherLlm.generateDiagnosticReport(
      className: className,
      studentCount: studentCount,
      topGaps: topGaps,
      language: language,
    );

    return TeacherCopilotResult(
      voiceResponse: VoiceResponse(
        text: llmResult.text,
        textLocal: llmResult.text,
        estimatedDurationSeconds: 20,
        requiresConfirmation: false,
      ),
    );
  }

  Future<TeacherCopilotResult> _handleRemediationRequest(
    Map<String, dynamic> params,
  ) async {
    final studentId = params['studentId'] as String?;
    final competencyId = params['competencyId'] as String?;

    if (studentId == null || competencyId == null) {
      return const TeacherCopilotResult(
        voiceResponse: VoiceResponse(
          text: 'Missing student or competency information for remediation.',
          textLocal:
              'उपचारात्मक योजनेसाठी विद्यार्थी किंवा कौशल्य माहिती आवश्यक आहे.',
          estimatedDurationSeconds: 4,
        ),
      );
    }

    return TeacherCopilotResult(
      voiceResponse: VoiceResponse(
        text: 'Generating remediation plan. Please check the plan on screen.',
        textLocal: 'उपचारात्मक योजना तयार करत आहे. कृपया पडद्यावर तपासा.',
        estimatedDurationSeconds: 3,
        requiresConfirmation: false,
      ),
    );
  }

  Future<TeacherCopilotResult> _handleScriptGeneration(
    Map<String, dynamic> params,
  ) async {
    final competencyId = params['competencyId'] as String?;
    final comp = competencyId != null ? graph.get(competencyId) : null;

    if (comp == null) {
      return const TeacherCopilotResult(
        voiceResponse: VoiceResponse(
          text: 'Competency not found. Please select a valid competency.',
          textLocal: 'कौशल्य सापडले नाही. कृपया वैध कौशल्य निवडा.',
          estimatedDurationSeconds: 4,
        ),
      );
    }

    return TeacherCopilotResult(
      voiceResponse: VoiceResponse(
        text:
            'Generating teaching script for ${comp.title}. Please check the script on screen.',
        textLocal:
            '${comp.titleLocal} साठी अध्यापन स्क्रिप्ट तयार करत आहे. कृपया पडद्यावर तपासा.',
        estimatedDurationSeconds: 3,
        requiresConfirmation: false,
      ),
    );
  }

  Future<TeacherCopilotResult> _handleClassReport(
    Map<String, dynamic> params,
  ) async {
    final className = params['className'] as String? ?? 'Class';

    return TeacherCopilotResult(
      voiceResponse: VoiceResponse(
        text: 'Generating diagnostic report for $className.',
        textLocal: '$className साठी निदान अहवाल तयार करत आहे.',
        estimatedDurationSeconds: 4,
        requiresConfirmation: false,
      ),
    );
  }

  Future<TeacherCopilotResult> _handleGapConfirmation(
    Map<String, dynamic> params,
  ) async {
    return TeacherCopilotResult(
      voiceResponse: VoiceResponse(
        text: 'Gap confirmed. Updating student profile.',
        textLocal: 'अंतराची पुष्टी झाली. विद्यार्थी प्रोफाइल अपडेट करत आहे.',
        estimatedDurationSeconds: 3,
      ),
    );
  }

  Future<TeacherCopilotResult> _handleGapRejection(
    Map<String, dynamic> params,
  ) async {
    return TeacherCopilotResult(
      voiceResponse: VoiceResponse(
        text: 'Gap rejected. Reassessing student competency state.',
        textLocal:
            'अंतर नाकारले. विद्यार्थी कौशल्य स्थितीचे पुनर्मूल्यांकन करत आहे.',
        estimatedDurationSeconds: 3,
      ),
    );
  }

  Future<TeacherCopilotResult> _handleDiagnosisRequest(
    Map<String, dynamic> params,
  ) async {
    return TeacherCopilotResult(
      voiceResponse: VoiceResponse(
        text:
            'Starting diagnostic assessment. Please configure the session on screen.',
        textLocal:
            'निदान मूल्यमापन सुरू करत आहे. कृपया पडद्यावर सत्र कॉन्फिगर करा.',
        estimatedDurationSeconds: 4,
        requiresConfirmation: false,
      ),
    );
  }

  Future<TeacherCopilotResult> _handleGroupSession(
    Map<String, dynamic> params,
  ) async {
    return TeacherCopilotResult(
      voiceResponse: VoiceResponse(
        text:
            'Starting group session. Select students and competencies on screen.',
        textLocal:
            'गट सत्र सुरू करत आहे. कृपया पडद्यावर विद्यार्थी आणि कौशल्ये निवडा.',
        estimatedDurationSeconds: 4,
        requiresConfirmation: false,
      ),
    );
  }
}

final teacherCopilotAgentProvider = Provider<TeacherCopilotAgent>((ref) {
  final graph =
      ref.watch(competencyGraphProvider).valueOrNull ?? CompetencyGraph();
  final teacherLlm = TeacherLlm();
  return TeacherCopilotAgent(
    gapSummarizer: GapSummarizer(graph: graph),
    remediationMatcher: RemediationMatcher(
      graph: graph,
      teacherLlm: teacherLlm,
    ),
    scriptGenerator: ScriptGenerator(teacherLlm: teacherLlm, graph: graph),
    voiceResponder: VoiceResponder(),
    graph: graph,
    teacherLlm: teacherLlm,
  );
});
