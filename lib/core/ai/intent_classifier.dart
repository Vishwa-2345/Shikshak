import 'package:shikshak_setu/data/models/teacher_action.dart';

class IntentClassification {
  final AgentActionType actionType;
  final double confidence;
  final Map<String, dynamic> extractedParams;
  final String rawTranscript;

  const IntentClassification({
    required this.actionType,
    required this.confidence,
    this.extractedParams = const {},
    required this.rawTranscript,
  });
}

class IntentClassifier {
  final Map<RegExp, AgentActionType> _patterns = {
    RegExp(
      r'(diagnos|check|test|assess|evaluate|exam).*(student|class|grade|batch)',
      caseSensitive: false,
    ): AgentActionType.startDiagnosis,
    RegExp(r'(answer|correct|right|wrong|solve)', caseSensitive: false):
        AgentActionType.answerQuestion,
    RegExp(r'(confirm|yes|right|correct|agree)', caseSensitive: false):
        AgentActionType.confirmGap,
    RegExp(r'(reject|wrong|no|incorrect|disagree)', caseSensitive: false):
        AgentActionType.rejectGap,
    RegExp(
      r'(remed|help|suggest|material|resource|activity)',
      caseSensitive: false,
    ): AgentActionType.requestRemediation,
    RegExp(
      r'(group|batch|class).*(session|activity|teach)',
      caseSensitive: false,
    ): AgentActionType.startGroupSession,
    RegExp(
      r'(report|progress|result|summary|performance)',
      caseSensitive: false,
    ): AgentActionType.viewReport,
    RegExp(r'(script|lesson|plan|teach.*how|explain)', caseSensitive: false):
        AgentActionType.generateScript,
  };

  final Map<RegExp, String Function(String)> _paramExtractors = {
    RegExp(r'(?:grade|class)\s*(\d+)', caseSensitive: false): (m) {
      final match = RegExp(
        r'(?:grade|class)\s*(\d+)',
        caseSensitive: false,
      ).firstMatch(m);
      return match?.group(1) ?? '';
    },
    RegExp(r'(?:subject|topic|concept)\s*(\w+)', caseSensitive: false): (m) {
      final match = RegExp(
        r'(?:subject|topic|concept)\s*(\w+)',
        caseSensitive: false,
      ).firstMatch(m);
      return match?.group(1) ?? '';
    },
  };

  IntentClassification classify(String transcript) {
    final lower = transcript.toLowerCase();

    for (final entry in _patterns.entries) {
      if (entry.key.hasMatch(lower)) {
        final params = <String, dynamic>{};
        for (final extractor in _paramExtractors.entries) {
          final match = extractor.key.firstMatch(lower);
          if (match != null) {
            final value = match.group(1) ?? '';
            if (value.isNotEmpty) {
              final label = extractor.key.pattern;
              params[label] = value;
            }
          }
        }
        return IntentClassification(
          actionType: entry.value,
          confidence: 0.85,
          extractedParams: params,
          rawTranscript: transcript,
        );
      }
    }

    return IntentClassification(
      actionType: AgentActionType.unknown,
      confidence: 0.3,
      rawTranscript: transcript,
    );
  }

  IntentClassification classifyOffline(String transcript) {
    final keywords = transcript.toLowerCase().split(RegExp(r'\s+'));

    if (keywords.any(
      (k) => ['diagnose', 'check', 'test', 'assess'].contains(k),
    )) {
      return IntentClassification(
        actionType: AgentActionType.startDiagnosis,
        confidence: 0.7,
        rawTranscript: transcript,
      );
    }
    if (keywords.any(
      (k) => ['confirm', 'yes', 'correct', 'right'].contains(k),
    )) {
      return IntentClassification(
        actionType: AgentActionType.confirmGap,
        confidence: 0.65,
        rawTranscript: transcript,
      );
    }
    return IntentClassification(
      actionType: AgentActionType.unknown,
      confidence: 0.3,
      rawTranscript: transcript,
    );
  }
}
