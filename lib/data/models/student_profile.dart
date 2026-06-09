class StudentProfile {
  final String id;
  final String teacherId;
  final String name;
  final String? udiseCode;
  final String grade;
  final List<String> languages;
  final DateTime createdAt;
  final DateTime? lastAssessedAt;
  final Map<String, dynamic>? metadata;

  const StudentProfile({
    required this.id,
    required this.teacherId,
    required this.name,
    this.udiseCode,
    required this.grade,
    this.languages = const ['Marathi'],
    required this.createdAt,
    this.lastAssessedAt,
    this.metadata,
  });

  StudentProfile copyWith({
    String? id,
    String? teacherId,
    String? name,
    String? udiseCode,
    String? grade,
    List<String>? languages,
    DateTime? createdAt,
    DateTime? lastAssessedAt,
    Map<String, dynamic>? metadata,
  }) {
    return StudentProfile(
      id: id ?? this.id,
      teacherId: teacherId ?? this.teacherId,
      name: name ?? this.name,
      udiseCode: udiseCode ?? this.udiseCode,
      grade: grade ?? this.grade,
      languages: languages ?? this.languages,
      createdAt: createdAt ?? this.createdAt,
      lastAssessedAt: lastAssessedAt ?? this.lastAssessedAt,
      metadata: metadata ?? this.metadata,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'teacherId': teacherId,
    'name': name,
    'udiseCode': udiseCode,
    'grade': grade,
    'languages': languages,
    'createdAt': createdAt.toIso8601String(),
    'lastAssessedAt': lastAssessedAt?.toIso8601String(),
    'metadata': metadata,
  };

  factory StudentProfile.fromJson(Map<String, dynamic> json) => StudentProfile(
    id: json['id'] as String,
    teacherId: json['teacherId'] as String,
    name: json['name'] as String,
    udiseCode: json['udiseCode'] as String?,
    grade: json['grade'] as String,
    languages:
        (json['languages'] as List<dynamic>?)?.cast<String>() ?? ['Marathi'],
    createdAt: DateTime.parse(json['createdAt'] as String),
    lastAssessedAt: json['lastAssessedAt'] != null
        ? DateTime.parse(json['lastAssessedAt'] as String)
        : null,
    metadata: json['metadata'] as Map<String, dynamic>?,
  );
}

class LearningGap {
  final String studentId;
  final String competencyId;
  final String gapType;
  final double severity;
  final double teacherConfidence;
  final bool confirmedByTeacher;
  final String? suggestedRemediationId;
  final DateTime detectedAt;
  final DateTime? confirmedAt;

  const LearningGap({
    required this.studentId,
    required this.competencyId,
    required this.gapType,
    this.severity = 0.5,
    this.teacherConfidence = 0.0,
    this.confirmedByTeacher = false,
    this.suggestedRemediationId,
    required this.detectedAt,
    this.confirmedAt,
  });

  LearningGap copyWith({
    String? studentId,
    String? competencyId,
    String? gapType,
    double? severity,
    double? teacherConfidence,
    bool? confirmedByTeacher,
    String? suggestedRemediationId,
    DateTime? detectedAt,
    DateTime? confirmedAt,
  }) {
    return LearningGap(
      studentId: studentId ?? this.studentId,
      competencyId: competencyId ?? this.competencyId,
      gapType: gapType ?? this.gapType,
      severity: severity ?? this.severity,
      teacherConfidence: teacherConfidence ?? this.teacherConfidence,
      confirmedByTeacher: confirmedByTeacher ?? this.confirmedByTeacher,
      suggestedRemediationId:
          suggestedRemediationId ?? this.suggestedRemediationId,
      detectedAt: detectedAt ?? this.detectedAt,
      confirmedAt: confirmedAt ?? this.confirmedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'studentId': studentId,
    'competencyId': competencyId,
    'gapType': gapType,
    'severity': severity,
    'teacherConfidence': teacherConfidence,
    'confirmedByTeacher': confirmedByTeacher,
    'suggestedRemediationId': suggestedRemediationId,
    'detectedAt': detectedAt.toIso8601String(),
    'confirmedAt': confirmedAt?.toIso8601String(),
  };

  factory LearningGap.fromJson(Map<String, dynamic> json) => LearningGap(
    studentId: json['studentId'] as String,
    competencyId: json['competencyId'] as String,
    gapType: json['gapType'] as String,
    severity: (json['severity'] as num?)?.toDouble() ?? 0.5,
    teacherConfidence: (json['teacherConfidence'] as num?)?.toDouble() ?? 0.0,
    confirmedByTeacher: json['confirmedByTeacher'] as bool? ?? false,
    suggestedRemediationId: json['suggestedRemediationId'] as String?,
    detectedAt: DateTime.parse(json['detectedAt'] as String),
    confirmedAt: json['confirmedAt'] != null
        ? DateTime.parse(json['confirmedAt'] as String)
        : null,
  );
}
