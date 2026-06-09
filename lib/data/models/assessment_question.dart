enum QuestionType { mcq, fillBlank, oral, bubbleSheet }

enum Difficulty { easy, medium, hard }

class AssessmentQuestion {
  final String id;
  final String competencyId;
  final QuestionType type;
  final String stem;
  final String stemLocal;
  final List<String> options;
  final List<String> optionsLocal;
  final int correctIndex;
  final String? correctAnswer;
  final Difficulty difficulty;
  final double discriminationIndex;
  final String? sourceContentId;
  final bool reviewed;

  const AssessmentQuestion({
    required this.id,
    required this.competencyId,
    required this.type,
    required this.stem,
    required this.stemLocal,
    this.options = const [],
    this.optionsLocal = const [],
    required this.correctIndex,
    this.correctAnswer,
    this.difficulty = Difficulty.medium,
    this.discriminationIndex = 0.5,
    this.sourceContentId,
    this.reviewed = false,
  });

  AssessmentQuestion copyWith({
    String? id,
    String? competencyId,
    QuestionType? type,
    String? stem,
    String? stemLocal,
    List<String>? options,
    List<String>? optionsLocal,
    int? correctIndex,
    String? correctAnswer,
    Difficulty? difficulty,
    double? discriminationIndex,
    String? sourceContentId,
    bool? reviewed,
  }) {
    return AssessmentQuestion(
      id: id ?? this.id,
      competencyId: competencyId ?? this.competencyId,
      type: type ?? this.type,
      stem: stem ?? this.stem,
      stemLocal: stemLocal ?? this.stemLocal,
      options: options ?? this.options,
      optionsLocal: optionsLocal ?? this.optionsLocal,
      correctIndex: correctIndex ?? this.correctIndex,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      difficulty: difficulty ?? this.difficulty,
      discriminationIndex: discriminationIndex ?? this.discriminationIndex,
      sourceContentId: sourceContentId ?? this.sourceContentId,
      reviewed: reviewed ?? this.reviewed,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'competencyId': competencyId,
    'type': type.name,
    'stem': stem,
    'stemLocal': stemLocal,
    'options': options,
    'optionsLocal': optionsLocal,
    'correctIndex': correctIndex,
    'correctAnswer': correctAnswer,
    'difficulty': difficulty.name,
    'discriminationIndex': discriminationIndex,
    'sourceContentId': sourceContentId,
    'reviewed': reviewed,
  };

  factory AssessmentQuestion.fromJson(Map<String, dynamic> json) =>
      AssessmentQuestion(
        id: json['id'] as String,
        competencyId: json['competencyId'] as String,
        type: QuestionType.values.byName(json['type'] as String),
        stem: json['stem'] as String,
        stemLocal: json['stemLocal'] as String,
        options: (json['options'] as List<dynamic>?)?.cast<String>() ?? [],
        optionsLocal:
            (json['optionsLocal'] as List<dynamic>?)?.cast<String>() ?? [],
        correctIndex: (json['correctIndex'] as num?)?.toInt() ?? 0,
        correctAnswer: json['correctAnswer'] as String?,
        difficulty: json['difficulty'] != null
            ? Difficulty.values.byName(json['difficulty'] as String)
            : Difficulty.medium,
        discriminationIndex:
            (json['discriminationIndex'] as num?)?.toDouble() ?? 0.5,
        sourceContentId: json['sourceContentId'] as String?,
        reviewed: json['reviewed'] as bool? ?? false,
      );
}
