class LlmGenerationResult {
  final String text;
  final double tokensPerSecond;
  final bool completed;

  const LlmGenerationResult({
    required this.text,
    this.tokensPerSecond = 0,
    this.completed = true,
  });
}

class TeacherLlm {
  bool _isLoaded = false;

  bool get isLoaded => _isLoaded;

  Future<bool> load() async {
    await Future.delayed(const Duration(milliseconds: 100));
    _isLoaded = true;
    return true;
  }

  Future<void> unload() async {
    _isLoaded = false;
  }

  Future<LlmGenerationResult> generateGapSummary({
    required String studentName,
    required double masteryProb,
    required int gapsFound,
    required List<String> gapCompetencyNames,
    String language = 'mr',
  }) async {
    final summary = _buildTemplate(
      studentName: studentName,
      masteryProb: masteryProb,
      gapsFound: gapsFound,
      gapCompetencyNames: gapCompetencyNames,
      language: language,
    );
    return LlmGenerationResult(text: summary);
  }

  Future<LlmGenerationResult> generateRemediationSuggestion({
    required String competencyName,
    required String subject,
    required String grade,
    String language = 'mr',
  }) async {
    return LlmGenerationResult(
      text: _templateRemediation(competencyName, subject, grade, language),
    );
  }

  Future<LlmGenerationResult> generateTeachingScript({
    required String competencyName,
    required String grade,
    required List<String> gapAreas,
    String language = 'mr',
  }) async {
    return LlmGenerationResult(
      text: _templateScript(competencyName, grade, gapAreas, language),
    );
  }

  Future<LlmGenerationResult> generateDiagnosticReport({
    required String className,
    required int studentCount,
    required List<String> topGaps,
    String language = 'mr',
  }) async {
    return LlmGenerationResult(
      text: _templateReport(className, studentCount, topGaps, language),
    );
  }

  String _buildTemplate({
    required String studentName,
    required double masteryProb,
    required int gapsFound,
    required List<String> gapCompetencyNames,
    required String language,
  }) {
    final pct = (masteryProb * 100).toStringAsFixed(0);
    final gapList = gapCompetencyNames.take(3).join(', ');

    if (language == 'mr') {
      return '$studentName: ${pct}% निपुणता. $gapsFound अंतर आढळले. '
          'मुख्य अंतर: $gapList. '
          'शिक्षकांनी पुष्टी करावी आणि उपचारात्मक उपक्रम सुरू करावेत.';
    }
    return '$studentName: ${pct}% mastery. $gapsFound gaps detected. '
        'Key gaps: $gapList. '
        'Teacher confirmation needed before remediation.';
  }

  String _templateRemediation(
    String competency,
    String subject,
    String grade,
    String lang,
  ) {
    if (lang == 'mr') {
      return '$grade मधील $subject विषयातील "$competency" साठी उपचारात्मक उपक्रम:\n'
          '1. मूर्त वस्तू वापरून संकल्पना समजावून सांगा.\n'
          '2. गटांमध्ये सराव कृती करा.\n'
          '3. DIKSHA वरून संबंधित साधने वापरा.';
    }
    return 'Remediation for "$competency" ($subject, $grade):\n'
        '1. Use concrete objects to explain the concept.\n'
        '2. Practice in small groups.\n'
        '3. Use DIKSHA resources for additional support.';
  }

  String _templateScript(
    String competency,
    String grade,
    List<String> gaps,
    String lang,
  ) {
    final gapTips = gaps
        .take(2)
        .map((g) => '• $g: पुनरावलोकन आवश्यक')
        .join('\n');
    if (lang == 'mr') {
      return '## अध्यापन स्क्रिप्ट: $competency ($grade)\n\n'
          '**पायरी १:** प्रस्तावना आणि पूर्वज्ञान तपासणी (५ मिनिटे)\n'
          '**पायरी २:** मुख्य संकल्पना स्पष्टीकरण (१० मिनिटे)\n'
          '**पायरी ३:** उदाहरणे आणि सराव (१० मिनिटे)\n'
          '**पायरी ४:** मूल्यमापन (५ मिनिटे)\n\n'
          '**अंतर भरून काढण्यासाठी:**\n$gapTips';
    }
    return '## Teaching Script: $competency ($grade)\n\n'
        '**Step 1:** Introduction & Prerequisite Check (5 min)\n'
        '**Step 2:** Core Concept Explanation (10 min)\n'
        '**Step 3:** Examples & Practice (10 min)\n'
        '**Step 4:** Assessment (5 min)\n\n'
        '**Gap-Fill Tips:**\n${gaps.take(2).map((g) => '• $g: Review needed').join('\n')}';
  }

  String _templateReport(
    String className,
    int count,
    List<String> gaps,
    String lang,
  ) {
    if (lang == 'mr') {
      return '## वर्ग निदान अहवाल: $className\n'
          'एकूण विद्यार्थी: $count\n'
          'शीर्ष अंतर:\n${gaps.take(5).toList().asMap().entries.map((e) => '${e.key + 1}. ${e.value}').join('\n')}';
    }
    return '## Class Diagnostic Report: $className\n'
        'Total students: $count\n'
        'Top gaps:\n${gaps.take(5).toList().asMap().entries.map((e) => '${e.key + 1}. ${e.value}').join('\n')}';
  }
}
