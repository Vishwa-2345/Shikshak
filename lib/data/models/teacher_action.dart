enum AgentActionType {
  startDiagnosis,
  answerQuestion,
  confirmGap,
  rejectGap,
  requestRemediation,
  startGroupSession,
  viewReport,
  generateScript,
  unknown,
}

class TeacherAction {
  final AgentActionType type;
  final Map<String, dynamic> parameters;
  final String? voiceTranscript;
  final double confidence;
  final DateTime timestamp;

  const TeacherAction({
    required this.type,
    this.parameters = const {},
    this.voiceTranscript,
    this.confidence = 1.0,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'type': type.name,
    'parameters': parameters,
    'voiceTranscript': voiceTranscript,
    'confidence': confidence,
    'timestamp': timestamp.toIso8601String(),
  };

  factory TeacherAction.fromJson(Map<String, dynamic> json) => TeacherAction(
    type: AgentActionType.values.byName(json['type'] as String),
    parameters: (json['parameters'] as Map<String, dynamic>?) ?? {},
    voiceTranscript: json['voiceTranscript'] as String?,
    confidence: (json['confidence'] as num?)?.toDouble() ?? 1.0,
    timestamp: DateTime.parse(json['timestamp'] as String),
  );
}
