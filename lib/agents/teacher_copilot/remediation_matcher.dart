import 'package:shikshak_setu/data/models/competency.dart';
import 'package:shikshak_setu/data/models/student_profile.dart';
import 'package:shikshak_setu/core/knowledge/competency_graph.dart';
import 'package:shikshak_setu/core/ai/teacher_llm.dart';

class RemediationActivity {
  final String id;
  final String title;
  final String titleLocal;
  final String description;
  final String descriptionLocal;
  final String type;
  final int durationMinutes;
  final String? dialCode;
  final String? dikshaResourceId;
  final List<String> targetCompetencyIds;
  final String difficulty;

  const RemediationActivity({
    required this.id,
    required this.title,
    required this.titleLocal,
    required this.description,
    required this.descriptionLocal,
    required this.type,
    required this.durationMinutes,
    this.dialCode,
    this.dikshaResourceId,
    this.targetCompetencyIds = const [],
    this.difficulty = 'medium',
  });
}

class RemediationPlan {
  final String studentId;
  final String studentName;
  final String competencyId;
  final String competencyName;
  final String competencyNameLocal;
  final String gapType;
  final double severity;
  final List<RemediationActivity> activities;
  final String teacherGuidance;
  final String teacherGuidanceLocal;

  const RemediationPlan({
    required this.studentId,
    required this.studentName,
    required this.competencyId,
    required this.competencyName,
    required this.competencyNameLocal,
    required this.gapType,
    required this.severity,
    required this.activities,
    required this.teacherGuidance,
    required this.teacherGuidanceLocal,
  });
}

class ClassRemediationPlan {
  final String className;
  final List<RemediationPlan> individualPlans;
  final List<RemediationActivity> groupActivities;
  final List<String> commonGapCompetencyIds;
  final String classRecommendation;
  final String classRecommendationLocal;

  const ClassRemediationPlan({
    required this.className,
    required this.individualPlans,
    required this.groupActivities,
    required this.commonGapCompetencyIds,
    required this.classRecommendation,
    required this.classRecommendationLocal,
  });
}

class RemediationMatcher {
  final CompetencyGraph graph;
  final TeacherLlm teacherLlm;
  final List<RemediationActivity> activityLibrary;

  const RemediationMatcher({
    required this.graph,
    required this.teacherLlm,
    this.activityLibrary = const [],
  });

  Future<RemediationPlan> matchForGap({
    required String studentId,
    required String studentName,
    required LearningGap gap,
    required Competency competency,
    String language = 'mr',
  }) async {
    final matched = _findActivities(competency, gap.gapType);
    final guidance = await _generateGuidance(competency, gap, language);

    return RemediationPlan(
      studentId: studentId,
      studentName: studentName,
      competencyId: gap.competencyId,
      competencyName: competency.title,
      competencyNameLocal: competency.titleLocal,
      gapType: gap.gapType,
      severity: gap.severity,
      activities: matched,
      teacherGuidance: guidance.text,
      teacherGuidanceLocal: guidance.text,
    );
  }

  Future<List<RemediationPlan>> matchForStudent({
    required String studentId,
    required String studentName,
    required List<LearningGap> gaps,
    required Map<String, Competency> competencyMap,
    String language = 'mr',
  }) async {
    final plans = <RemediationPlan>[];
    for (final gap in gaps) {
      final competency = competencyMap[gap.competencyId];
      if (competency == null) continue;
      plans.add(
        await matchForGap(
          studentId: studentId,
          studentName: studentName,
          gap: gap,
          competency: competency,
          language: language,
        ),
      );
    }
    return plans;
  }

  Future<ClassRemediationPlan> matchForClass({
    required String className,
    required Map<String, List<LearningGap>> gapsByStudent,
    required Map<String, String> studentNames,
    required Map<String, Competency> competencyMap,
    String language = 'mr',
  }) async {
    final plans = <RemediationPlan>[];
    final gapFreq = <String, int>{};

    for (final entry in gapsByStudent.entries) {
      final sid = entry.key;
      final name = studentNames[sid] ?? sid;
      for (final gap in entry.value) {
        final comp = competencyMap[gap.competencyId];
        if (comp == null) continue;
        plans.add(
          await matchForGap(
            studentId: sid,
            studentName: name,
            gap: gap,
            competency: comp,
            language: language,
          ),
        );
        gapFreq[gap.competencyId] = (gapFreq[gap.competencyId] ?? 0) + 1;
      }
    }

    final commonGaps = gapFreq.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final commonIds = commonGaps.take(3).map((e) => e.key).toList();

    final groupActivities = <RemediationActivity>[];
    for (final cid in commonIds) {
      final comp = competencyMap[cid];
      if (comp != null) {
        groupActivities.addAll(_findActivities(comp, 'below_threshold'));
      }
    }

    final llmResult = await teacherLlm.generateRemediationSuggestion(
      competencyName: commonIds.isNotEmpty
          ? (competencyMap[commonIds.first]?.title ?? commonIds.first)
          : 'General',
      subject: '',
      grade: '',
      language: language,
    );

    return ClassRemediationPlan(
      className: className,
      individualPlans: plans,
      groupActivities: groupActivities,
      commonGapCompetencyIds: commonIds,
      classRecommendation: llmResult.text,
      classRecommendationLocal: llmResult.text,
    );
  }

  List<RemediationActivity> _findActivities(
    Competency competency,
    String gapType,
  ) {
    final matched = <RemediationActivity>[];

    if (activityLibrary.isNotEmpty) {
      for (final activity in activityLibrary) {
        if (activity.targetCompetencyIds.contains(competency.id)) {
          matched.add(activity);
        }
      }
    }

    if (matched.isEmpty) {
      matched.addAll(_defaultActivities(competency, gapType));
    }

    return matched;
  }

  Future<LlmGenerationResult> _generateGuidance(
    Competency competency,
    LearningGap gap,
    String language,
  ) async {
    return teacherLlm.generateRemediationSuggestion(
      competencyName: competency.title,
      subject: competency.subject,
      grade: competency.grade,
      language: language,
    );
  }

  List<RemediationActivity> _defaultActivities(
    Competency competency,
    String gapType,
  ) {
    final base = <RemediationActivity>[
      RemediationActivity(
        id: '${competency.id}_concrete',
        title: 'Hands-on with Concrete Objects',
        titleLocal: 'मूर्त वस्तूंसह सराव',
        description: 'Use physical objects to demonstrate the concept',
        descriptionLocal: 'संकल्पना समजावून सांगण्यासाठी मूर्त वस्तू वापरा',
        type: 'hands_on',
        durationMinutes: 15,
        dialCode: competency.dialCodes.isNotEmpty
            ? competency.dialCodes.first
            : null,
        targetCompetencyIds: [competency.id],
      ),
      RemediationActivity(
        id: '${competency.id}_worksheet',
        title: 'Practice Worksheet',
        titleLocal: 'सराव पत्रिका',
        description: 'Guided practice with scaffolded problems',
        descriptionLocal: 'मार्गदर्शित सरावासह सोपी प्रश्नपत्रिका',
        type: 'worksheet',
        durationMinutes: 20,
        targetCompetencyIds: [competency.id],
      ),
      RemediationActivity(
        id: '${competency.id}_peer',
        title: 'Peer Learning Group',
        titleLocal: 'समवयस्क गट शिक्षण',
        description: 'Small group practice with peer support',
        descriptionLocal: 'समवयस्कांच्या मदतीने लहान गटात सराव',
        type: 'group',
        durationMinutes: 20,
        targetCompetencyIds: [competency.id],
      ),
    ];

    if (gapType == 'not_assessed') {
      base.add(
        RemediationActivity(
          id: '${competency.id}_diagnostic',
          title: 'Quick Diagnostic Check',
          titleLocal: 'त्वरित निदान तपासणी',
          description: 'Assess current understanding with 3-5 quick questions',
          descriptionLocal: '३-५ प्रश्नांसह सद्य समज तपासा',
          type: 'diagnostic',
          durationMinutes: 5,
          targetCompetencyIds: [competency.id],
        ),
      );
    }

    return base;
  }
}
