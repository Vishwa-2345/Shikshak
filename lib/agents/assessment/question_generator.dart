import 'package:shikshak_setu/data/models/competency.dart';
import 'package:shikshak_setu/data/models/assessment_question.dart';

class TemplateDefinition {
  final String pattern;
  final QuestionType type;
  final Difficulty difficulty;
  final String Function(Competency c) stemFn;
  final List<String> Function(Competency c) optionsFn;
  final int Function(Competency c) correctIndexFn;

  const TemplateDefinition({
    required this.pattern,
    required this.type,
    required this.difficulty,
    required this.stemFn,
    required this.optionsFn,
    required this.correctIndexFn,
  });
}

class QuestionGenerator {
  final Map<String, int> _usageCount = {};
  final List<TemplateDefinition> _templates = _createTemplates();

  static List<TemplateDefinition> _createTemplates() {
    return [
      TemplateDefinition(
        pattern: 'mcq_direct',
        type: QuestionType.mcq,
        difficulty: Difficulty.easy,
        stemFn: (c) => '${c.title} म्हणजे काय?',
        optionsFn: (c) {
          final lo = c.learningOutcomes.isNotEmpty
              ? c.learningOutcomes.first
              : c.title;
          return [lo, 'विरुद्ध संकल्पना', 'असंबंधित माहिती', 'यापैकी नाही'];
        },
        correctIndexFn: (_) => 0,
      ),
      TemplateDefinition(
        pattern: 'mcq_example',
        type: QuestionType.mcq,
        difficulty: Difficulty.medium,
        stemFn: (c) => 'खालीलपैकी कोणते ${c.title} चे उदाहरण आहे?',
        optionsFn: (c) {
          final keyword = c.keywords.isNotEmpty ? c.keywords.first : 'उदाहरण';
          return [
            '$keyword चे योग्य उदाहरण',
            '$keyword चा विरोध',
            'दुसऱ्या संकल्पनेचे उदाहरण',
            'यापैकी नाही',
          ];
        },
        correctIndexFn: (_) => 0,
      ),
      TemplateDefinition(
        pattern: 'mcq_application',
        type: QuestionType.mcq,
        difficulty: Difficulty.hard,
        stemFn: (c) =>
            '${c.title} शी संबंधित समस्या सोडवा: एका शेतकऱ्याकडे ५ आंबे आहेत. त्याने २ आंबे विकले. त्याच्याकडे किती आंबे शिल्लक राहिले?',
        optionsFn: (_) => ['२', '३', '७', '५'],
        correctIndexFn: (_) => 1,
      ),
      TemplateDefinition(
        pattern: 'oral_definition',
        type: QuestionType.oral,
        difficulty: Difficulty.easy,
        stemFn: (c) => '${c.title} म्हणजे काय ते तुमच्या शब्दात सांगा.',
        optionsFn: (_) => [],
        correctIndexFn: (_) => 0,
      ),
      TemplateDefinition(
        pattern: 'fill_blank',
        type: QuestionType.fillBlank,
        difficulty: Difficulty.medium,
        stemFn: (c) {
          final kw = c.keywords.isNotEmpty ? c.keywords.first : '____';
          return '$kw म्हणजे ${c.title} चा भाग आहे. ____ भरा.';
        },
        optionsFn: (_) => [],
        correctIndexFn: (_) => 0,
      ),
    ];
  }

  AssessmentQuestion generate(
    Competency competency, {
    int maxQuestions = 5,
    bool allowFillBlank = true,
  }) {
    final key = competency.id;
    _usageCount[key] = (_usageCount[key] ?? 0) + 1;
    final count = _usageCount[key]!;

    final available = _templates.where((t) {
      if (t.type == QuestionType.fillBlank && !allowFillBlank) return false;
      return true;
    }).toList();

    final template = available[(count - 1) % available.length];

    final id = 'q_${competency.id}_${DateTime.now().millisecondsSinceEpoch}';
    final stem = template.stemFn(competency);
    final options = template.optionsFn(competency);
    final correctIndex = template.correctIndexFn(competency);

    return AssessmentQuestion(
      id: id,
      competencyId: competency.id,
      type: template.type,
      stem: stem,
      stemLocal: stem,
      options: options,
      optionsLocal: options,
      correctIndex: correctIndex,
      difficulty: template.difficulty,
      discriminationIndex: _estimateDiscrimination(
        competency.difficulty,
        count,
      ),
    );
  }

  List<AssessmentQuestion> generateBatch(
    Competency competency, {
    int count = 3,
    bool shuffleTypes = true,
  }) {
    final questions = <AssessmentQuestion>[];
    for (var i = 0; i < count; i++) {
      questions.add(generate(competency));
    }
    return questions;
  }

  List<AssessmentQuestion> generateForChain(
    List<Competency> chain, {
    int perCompetency = 2,
  }) {
    final questions = <AssessmentQuestion>[];
    for (final c in chain) {
      questions.addAll(generateBatch(c, count: perCompetency));
    }
    return questions;
  }

  double _estimateDiscrimination(double difficulty, int usageCount) {
    return (0.5 + (usageCount * 0.05)).clamp(0.1, 0.9);
  }

  void resetUsage() => _usageCount.clear();
}
