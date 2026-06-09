class Competency {
  final String id;
  final String code;
  final String title;
  final String titleLocal;
  final String subject;
  final String grade;
  final String? chapterId;
  final List<String> prerequisites;
  final List<String> learningOutcomes;
  final double difficulty;
  final List<String> keywords;
  final String? dikshaFrameworkId;
  final List<String> dialCodes;
  final Map<String, dynamic>? metadata;

  const Competency({
    required this.id,
    required this.code,
    required this.title,
    required this.titleLocal,
    required this.subject,
    required this.grade,
    this.chapterId,
    this.prerequisites = const [],
    this.learningOutcomes = const [],
    this.difficulty = 0.5,
    this.keywords = const [],
    this.dikshaFrameworkId,
    this.dialCodes = const [],
    this.metadata,
  });

  Competency copyWith({
    String? id,
    String? code,
    String? title,
    String? titleLocal,
    String? subject,
    String? grade,
    String? chapterId,
    List<String>? prerequisites,
    List<String>? learningOutcomes,
    double? difficulty,
    List<String>? keywords,
    String? dikshaFrameworkId,
    List<String>? dialCodes,
    Map<String, dynamic>? metadata,
  }) {
    return Competency(
      id: id ?? this.id,
      code: code ?? this.code,
      title: title ?? this.title,
      titleLocal: titleLocal ?? this.titleLocal,
      subject: subject ?? this.subject,
      grade: grade ?? this.grade,
      chapterId: chapterId ?? this.chapterId,
      prerequisites: prerequisites ?? this.prerequisites,
      learningOutcomes: learningOutcomes ?? this.learningOutcomes,
      difficulty: difficulty ?? this.difficulty,
      keywords: keywords ?? this.keywords,
      dikshaFrameworkId: dikshaFrameworkId ?? this.dikshaFrameworkId,
      dialCodes: dialCodes ?? this.dialCodes,
      metadata: metadata ?? this.metadata,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'code': code,
    'title': title,
    'titleLocal': titleLocal,
    'subject': subject,
    'grade': grade,
    'chapterId': chapterId,
    'prerequisites': prerequisites,
    'learningOutcomes': learningOutcomes,
    'difficulty': difficulty,
    'keywords': keywords,
    'dikshaFrameworkId': dikshaFrameworkId,
    'dialCodes': dialCodes,
  };

  factory Competency.fromJson(Map<String, dynamic> json) => Competency(
    id: json['id'] as String,
    code: json['code'] as String,
    title: json['title'] as String,
    titleLocal: json['titleLocal'] as String,
    subject: json['subject'] as String,
    grade: json['grade'] as String,
    chapterId: json['chapterId'] as String?,
    prerequisites:
        (json['prerequisites'] as List<dynamic>?)?.cast<String>() ?? [],
    learningOutcomes:
        (json['learningOutcomes'] as List<dynamic>?)?.cast<String>() ?? [],
    difficulty: (json['difficulty'] as num?)?.toDouble() ?? 0.5,
    keywords: (json['keywords'] as List<dynamic>?)?.cast<String>() ?? [],
    dikshaFrameworkId: json['dikshaFrameworkId'] as String?,
    dialCodes: (json['dialCodes'] as List<dynamic>?)?.cast<String>() ?? [],
    metadata: json['metadata'] as Map<String, dynamic>?,
  );
}
