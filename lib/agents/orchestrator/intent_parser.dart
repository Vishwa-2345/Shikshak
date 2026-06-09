import 'package:shikshak_setu/core/ai/intent_classifier.dart';
import 'package:shikshak_setu/data/models/teacher_action.dart';

class ParsedIntent {
  final AgentActionType actionType;
  final double confidence;
  final Map<String, dynamic> extractedParams;
  final String rawTranscript;
  final String? studentId;
  final String? competencyId;
  final String? grade;
  final String? subject;
  final String? className;
  final bool needsDisambiguation;

  const ParsedIntent({
    required this.actionType,
    required this.confidence,
    this.extractedParams = const {},
    required this.rawTranscript,
    this.studentId,
    this.competencyId,
    this.grade,
    this.subject,
    this.className,
    this.needsDisambiguation = false,
  });

  TeacherAction toAction(DateTime timestamp) => TeacherAction(
    type: actionType,
    parameters: {
      ...extractedParams,
      if (studentId != null) 'studentId': studentId,
      if (competencyId != null) 'competencyId': competencyId,
      if (grade != null) 'grade': grade,
      if (subject != null) 'subject': subject,
      if (className != null) 'className': className,
    },
    voiceTranscript: rawTranscript,
    confidence: confidence,
    timestamp: timestamp,
  );
}

class IntentParser {
  final IntentClassifier _classifier;

  const IntentParser({required IntentClassifier classifier})
    : _classifier = classifier;

  static const double _highConfidenceThreshold = 0.7;
  static const double _lowConfidenceThreshold = 0.4;

  ParsedIntent parse(String transcript) {
    final classification = _classifier.classify(transcript);

    if (classification.confidence < _lowConfidenceThreshold) {
      return ParsedIntent(
        actionType: AgentActionType.unknown,
        confidence: classification.confidence,
        extractedParams: classification.extractedParams,
        rawTranscript: transcript,
        needsDisambiguation: true,
      );
    }

    final params = _extractStructuredParams(transcript, classification);
    final needsDisambig = classification.confidence < _highConfidenceThreshold;

    return ParsedIntent(
      actionType: classification.actionType,
      confidence: classification.confidence,
      extractedParams: classification.extractedParams,
      rawTranscript: transcript,
      studentId: params['studentId'] as String?,
      competencyId: params['competencyId'] as String?,
      grade: params['grade'] as String?,
      subject: params['subject'] as String?,
      className: params['className'] as String?,
      needsDisambiguation: needsDisambig,
    );
  }

  ParsedIntent parseOffline(String transcript) {
    final classification = _classifier.classifyOffline(transcript);

    return ParsedIntent(
      actionType: classification.actionType,
      confidence: classification.confidence,
      rawTranscript: transcript,
      needsDisambiguation: classification.confidence < _highConfidenceThreshold,
    );
  }

  Map<String, dynamic> _extractStructuredParams(
    String transcript,
    IntentClassification classification,
  ) {
    final params = <String, dynamic>{};
    final lower = transcript.toLowerCase();

    final gradeMatch = RegExp(
      r'(?:grade|class|standard|इयत्ता)\s*(\d+)',
      caseSensitive: false,
    ).firstMatch(lower);
    if (gradeMatch != null) params['grade'] = gradeMatch.group(1);

    final subjectMatch = RegExp(
      r'(?:subject|विषय)\s*(math|english|hindi|marathi|evs|science|गणित|इंग्रजी|हिंदी|मराठी|परिसर|विज्ञान)',
      caseSensitive: false,
    ).firstMatch(lower);
    if (subjectMatch != null) params['subject'] = subjectMatch.group(1);

    final competencyMatch = RegExp(
      r'(?:competency|skill|concept|topic|कौशल्य|संकल्पना)\s*([\w\s]+?)(?:\s*(?:for|of|in|साठी|चा)\s|$)',
      caseSensitive: false,
    ).firstMatch(lower);
    if (competencyMatch != null) {
      params['competencyId'] = competencyMatch.group(1)?.trim();
    }

    final nameMatch = RegExp(
      r'(?:student|name|विद्यार्थी|नाव)\s*([A-Z][a-z]+(?:\s[A-Z][a-z]+)?)',
    ).firstMatch(transcript);
    if (nameMatch != null) params['studentName'] = nameMatch.group(1);

    return params;
  }
}
