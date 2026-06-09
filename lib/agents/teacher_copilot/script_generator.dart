import 'package:shikshak_setu/core/ai/teacher_llm.dart';
import 'package:shikshak_setu/data/models/competency.dart';
import 'package:shikshak_setu/data/models/student_profile.dart';
import 'package:shikshak_setu/core/knowledge/competency_graph.dart';

enum ScriptFormat { detailed, quick, verbal }

class TeachingStep {
  final String title;
  final String titleLocal;
  final String description;
  final String descriptionLocal;
  final int durationMinutes;
  final String activityType;

  const TeachingStep({
    required this.title,
    required this.titleLocal,
    required this.description,
    required this.descriptionLocal,
    required this.durationMinutes,
    required this.activityType,
  });
}

class TeachingScript {
  final String competencyId;
  final String competencyName;
  final String competencyNameLocal;
  final String grade;
  final String subject;
  final ScriptFormat format;
  final List<TeachingStep> steps;
  final List<String> materials;
  final List<String> materialsLocal;
  final List<String> assessmentQuestions;
  final List<String> assessmentQuestionsLocal;
  final String fullScript;
  final String fullScriptLocal;

  const TeachingScript({
    required this.competencyId,
    required this.competencyName,
    required this.competencyNameLocal,
    required this.grade,
    required this.subject,
    required this.format,
    required this.steps,
    required this.materials,
    required this.materialsLocal,
    required this.assessmentQuestions,
    required this.assessmentQuestionsLocal,
    required this.fullScript,
    required this.fullScriptLocal,
  });
}

class ScriptGenerator {
  final TeacherLlm teacherLlm;
  final CompetencyGraph graph;

  const ScriptGenerator({required this.teacherLlm, required this.graph});

  Future<TeachingScript> generateForCompetency({
    required Competency competency,
    required List<LearningGap> gaps,
    ScriptFormat format = ScriptFormat.detailed,
    String language = 'mr',
  }) async {
    final gapAreas = gaps
        .map((g) => graph.get(g.competencyId))
        .whereType<Competency>()
        .map((c) => c.titleLocal)
        .toList();

    final llmResult = await teacherLlm.generateTeachingScript(
      competencyName: competency.title,
      grade: competency.grade,
      gapAreas: gapAreas.isNotEmpty ? gapAreas : ['Fundamental understanding'],
      language: language,
    );

    final steps = _buildSteps(competency, gapAreas, format, language);
    final materials = _buildMaterials(competency, language);

    return TeachingScript(
      competencyId: competency.id,
      competencyName: competency.title,
      competencyNameLocal: competency.titleLocal,
      grade: competency.grade,
      subject: competency.subject,
      format: format,
      steps: steps,
      materials: materials,
      materialsLocal: materials,
      assessmentQuestions: _buildAssessmentQs(competency),
      assessmentQuestionsLocal: _buildAssessmentQs(competency),
      fullScript: llmResult.text,
      fullScriptLocal: llmResult.text,
    );
  }

  Future<TeachingScript> generateQuickScript({
    required Competency competency,
    required List<LearningGap> gaps,
    String language = 'mr',
  }) async {
    return generateForCompetency(
      competency: competency,
      gaps: gaps,
      format: ScriptFormat.quick,
      language: language,
    );
  }

  List<TeachingStep> _buildSteps(
    Competency competency,
    List<String> gapAreas,
    ScriptFormat format,
    String language,
  ) {
    final isMr = language == 'mr';
    final isQuick = format == ScriptFormat.quick;

    final steps = <TeachingStep>[
      TeachingStep(
        title: 'Introduction',
        titleLocal: 'प्रस्तावना',
        description: isQuick
            ? 'Quick hook question to engage students'
            : 'Greet students. Connect to prior knowledge with a hook question. State the learning goal.',
        descriptionLocal: isQuick
            ? 'विद्यार्थ्यांना गुंतवण्यासाठी प्रश्न'
            : 'विद्यार्थ्यांचे स्वागत. पूर्वज्ञानाशी संबंध जोडा. शिक्षण उद्दिष्ट सांगा.',
        durationMinutes: isQuick ? 2 : 5,
        activityType: 'introduction',
      ),
      TeachingStep(
        title: 'Concept Explanation',
        titleLocal: 'संकल्पना स्पष्टीकरण',
        description: isQuick
            ? 'Explain core idea with 1-2 examples'
            : 'Explain the core concept using concrete examples and visual aids. Use local language. Check for understanding.',
        descriptionLocal: isQuick
            ? '१-२ उदाहरणांसह मुख्य कल्पना स्पष्ट करा'
            : 'मूर्त उदाहरणे आणि दृश्य साधने वापरून मुख्य संकल्पना स्पष्ट करा. स्थानिक भाषा वापरा. समज तपासा.',
        durationMinutes: isQuick ? 5 : 10,
        activityType: 'instruction',
      ),
      TeachingStep(
        title: 'Guided Practice',
        titleLocal: 'मार्गदर्शित सराव',
        description: isQuick
            ? 'Solve 2-3 problems together'
            : 'Work through examples step-by-step with the class. Call students to the board. Correct misconceptions.',
        descriptionLocal: isQuick
            ? 'एकत्र २-३ प्रश्न सोडवा'
            : 'वर्गासह चरण-दर-चरण उदाहरणे सोडवा. विद्यार्थ्यांना फळीवर बोलावा. गैरसमज दूर करा.',
        durationMinutes: isQuick ? 5 : 10,
        activityType: 'practice',
      ),
      TeachingStep(
        title: 'Independent Work',
        titleLocal: 'स्वतंत्र सराव',
        description: isQuick
            ? '3-5 quick practice items'
            : 'Students work individually on scaffolded problems. Circulate and provide support.',
        descriptionLocal: isQuick
            ? '३-५ द्रुत सराव प्रश्न'
            : 'विद्यार्थी वैयक्तिकरित्या सराव करतात. फिरून मदत करा.',
        durationMinutes: isQuick ? 3 : 10,
        activityType: 'assessment',
      ),
    ];

    if (!isQuick) {
      steps.add(
        TeachingStep(
          title: 'Review & Wrap-up',
          titleLocal: 'पुनरावलोकन आणि सारांश',
          description:
              'Recap key points. Assign practice. Preview next session.',
          descriptionLocal:
              'मुख्य मुद्दे सारांशित करा. सराव द्या. पुढील सत्राची ओळख करा.',
          durationMinutes: 5,
          activityType: 'closure',
        ),
      );
    }

    return steps;
  }

  List<String> _buildMaterials(Competency competency, String language) {
    final isMr = language == 'mr';
    return [
      isMr ? 'फळा/पांढरी फळा आणि मार्कर' : 'Blackboard/whiteboard and markers',
      isMr
          ? 'मूर्त वस्तू (दगड, बिया, चित्रे)'
          : 'Concrete objects (stones, seeds, pictures)',
      isMr
          ? 'सराव पत्रिका (५-१० प्रश्न)'
          : 'Practice worksheet (5-10 questions)',
      if (competency.dialCodes.isNotEmpty)
        isMr
            ? 'DIKSHA डायल कोड: ${competency.dialCodes.first}'
            : 'DIKSHA Dial Code: ${competency.dialCodes.first}',
    ];
  }

  List<String> _buildAssessmentQs(Competency competency) {
    return [
      'Can you explain this in your own words?',
      'Show me how to solve this problem.',
      'What is the most important thing you learned?',
    ];
  }
}
