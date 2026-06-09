enum SessionStatus { notStarted, inProgress, completed, aborted }

class StudentResponse {
  final String studentId;
  final String questionId;
  final String? selectedOption;
  final String? spokenAnswer;
  final bool correct;
  final double confidence;
  final int timeMs;
  final int attemptNumber;
  final DateTime timestamp;

  const StudentResponse({
    required this.studentId,
    required this.questionId,
    this.selectedOption,
    this.spokenAnswer,
    required this.correct,
    this.confidence = 1.0,
    this.timeMs = 0,
    this.attemptNumber = 1,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'studentId': studentId,
    'questionId': questionId,
    'selectedOption': selectedOption,
    'spokenAnswer': spokenAnswer,
    'correct': correct,
    'confidence': confidence,
    'timeMs': timeMs,
    'attemptNumber': attemptNumber,
    'timestamp': timestamp.toIso8601String(),
  };

  factory StudentResponse.fromJson(Map<String, dynamic> json) =>
      StudentResponse(
        studentId: json['studentId'] as String,
        questionId: json['questionId'] as String,
        selectedOption: json['selectedOption'] as String?,
        spokenAnswer: json['spokenAnswer'] as String?,
        correct: json['correct'] as bool,
        confidence: (json['confidence'] as num?)?.toDouble() ?? 1.0,
        timeMs: (json['timeMs'] as num?)?.toInt() ?? 0,
        attemptNumber: (json['attemptNumber'] as num?)?.toInt() ?? 1,
        timestamp: DateTime.parse(json['timestamp'] as String),
      );
}

class MasteryState {
  final String studentId;
  final String competencyId;
  final double masteryProb;
  final double confidenceLower;
  final double confidenceUpper;
  final int questionCount;
  final int correctCount;
  final DateTime lastUpdated;

  const MasteryState({
    required this.studentId,
    required this.competencyId,
    required this.masteryProb,
    this.confidenceLower = 0.0,
    this.confidenceUpper = 1.0,
    this.questionCount = 0,
    this.correctCount = 0,
    required this.lastUpdated,
  });

  MasteryState copyWith({
    String? studentId,
    String? competencyId,
    double? masteryProb,
    double? confidenceLower,
    double? confidenceUpper,
    int? questionCount,
    int? correctCount,
    DateTime? lastUpdated,
  }) {
    return MasteryState(
      studentId: studentId ?? this.studentId,
      competencyId: competencyId ?? this.competencyId,
      masteryProb: masteryProb ?? this.masteryProb,
      confidenceLower: confidenceLower ?? this.confidenceLower,
      confidenceUpper: confidenceUpper ?? this.confidenceUpper,
      questionCount: questionCount ?? this.questionCount,
      correctCount: correctCount ?? this.correctCount,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  double get masteryLabel => masteryProb >= 0.8
      ? 1.0
      : masteryProb >= 0.5
      ? 0.5
      : 0.0;

  Map<String, dynamic> toJson() => {
    'studentId': studentId,
    'competencyId': competencyId,
    'masteryProb': masteryProb,
    'confidenceLower': confidenceLower,
    'confidenceUpper': confidenceUpper,
    'questionCount': questionCount,
    'correctCount': correctCount,
    'lastUpdated': lastUpdated.toIso8601String(),
  };

  factory MasteryState.fromJson(Map<String, dynamic> json) => MasteryState(
    studentId: json['studentId'] as String,
    competencyId: json['competencyId'] as String,
    masteryProb: (json['masteryProb'] as num).toDouble(),
    confidenceLower: (json['confidenceLower'] as num?)?.toDouble() ?? 0.0,
    confidenceUpper: (json['confidenceUpper'] as num?)?.toDouble() ?? 1.0,
    questionCount: (json['questionCount'] as num?)?.toInt() ?? 0,
    correctCount: (json['correctCount'] as num?)?.toInt() ?? 0,
    lastUpdated: DateTime.parse(json['lastUpdated'] as String),
  );
}

class AdaptiveSession {
  final String id;
  final String teacherId;
  final String? studentId;
  final String targetCompetencyId;
  final SessionStatus status;
  final List<String> visitedCompetencyIds;
  final List<StudentResponse> responses;
  final DateTime startedAt;
  final DateTime? completedAt;
  final Map<String, dynamic> config;

  const AdaptiveSession({
    required this.id,
    required this.teacherId,
    this.studentId,
    required this.targetCompetencyId,
    this.status = SessionStatus.notStarted,
    this.visitedCompetencyIds = const [],
    this.responses = const [],
    required this.startedAt,
    this.completedAt,
    this.config = const {},
  });

  AdaptiveSession copyWith({
    String? id,
    String? teacherId,
    String? studentId,
    String? targetCompetencyId,
    SessionStatus? status,
    List<String>? visitedCompetencyIds,
    List<StudentResponse>? responses,
    DateTime? startedAt,
    DateTime? completedAt,
    Map<String, dynamic>? config,
  }) {
    return AdaptiveSession(
      id: id ?? this.id,
      teacherId: teacherId ?? this.teacherId,
      studentId: studentId ?? this.studentId,
      targetCompetencyId: targetCompetencyId ?? this.targetCompetencyId,
      status: status ?? this.status,
      visitedCompetencyIds: visitedCompetencyIds ?? this.visitedCompetencyIds,
      responses: responses ?? this.responses,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      config: config ?? this.config,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'teacherId': teacherId,
    'studentId': studentId,
    'targetCompetencyId': targetCompetencyId,
    'status': status.name,
    'visitedCompetencyIds': visitedCompetencyIds,
    'responses': responses.map((r) => r.toJson()).toList(),
    'startedAt': startedAt.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
    'config': config,
  };

  factory AdaptiveSession.fromJson(
    Map<String, dynamic> json,
  ) => AdaptiveSession(
    id: json['id'] as String,
    teacherId: json['teacherId'] as String,
    studentId: json['studentId'] as String?,
    targetCompetencyId: json['targetCompetencyId'] as String,
    status: SessionStatus.values.byName(json['status'] as String),
    visitedCompetencyIds:
        (json['visitedCompetencyIds'] as List<dynamic>?)?.cast<String>() ?? [],
    responses:
        (json['responses'] as List<dynamic>?)
            ?.map((r) => StudentResponse.fromJson(r as Map<String, dynamic>))
            .toList() ??
        [],
    startedAt: DateTime.parse(json['startedAt'] as String),
    completedAt: json['completedAt'] != null
        ? DateTime.parse(json['completedAt'] as String)
        : null,
    config: (json['config'] as Map<String, dynamic>?) ?? const {},
  );
}
