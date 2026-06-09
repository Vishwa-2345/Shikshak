import 'package:shikshak_setu/data/models/assessment_question.dart';
import 'package:shikshak_setu/data/models/adaptive_session.dart';

class GradingResult {
  final bool correct;
  final double confidence;
  final int timeMs;
  final String? feedback;

  const GradingResult({
    required this.correct,
    this.confidence = 1.0,
    this.timeMs = 0,
    this.feedback,
  });
}

class Grader {
  GradingResult gradeMcq(AssessmentQuestion question, int selectedOption) {
    final correct = selectedOption == question.correctIndex;
    return GradingResult(
      correct: correct,
      confidence: 1.0,
      feedback: correct ? 'बरोबर!' : 'चुकले. पुन्हा प्रयत्न करा.',
    );
  }

  GradingResult gradeFillBlank(
    AssessmentQuestion question,
    String studentAnswer,
  ) {
    final expected = question.options.isNotEmpty ? question.options[0] : '';
    final normalStudent = studentAnswer.trim().toLowerCase();
    final normalExpected = expected.trim().toLowerCase();
    final correct = normalStudent == normalExpected;
    return GradingResult(
      correct: correct,
      confidence: correct ? 1.0 : 0.8,
      feedback: correct ? 'बरोबर!' : '"$expected" योग्य उत्तर आहे.',
    );
  }

  GradingResult gradeKeywordSpotter(
    AssessmentQuestion question,
    String spokenText, {
    required List<String> expectedKeywords,
    double matchThreshold = 0.6,
  }) {
    final lowerSpoken = spokenText.toLowerCase();
    var matchCount = 0;
    for (final keyword in expectedKeywords) {
      if (lowerSpoken.contains(keyword.toLowerCase())) {
        matchCount++;
      }
    }
    final matchRatio = matchCount / expectedKeywords.length;
    final correct = matchRatio >= matchThreshold;
    return GradingResult(
      correct: correct,
      confidence: matchRatio,
      feedback: correct
          ? 'योग्य! आवश्यक संकल्पना समजल्या.'
          : 'अपूर्ण उत्तर. $matchCount/${expectedKeywords.length} संकल्पना ओळखल्या.',
    );
  }

  GradingResult gradeOcrBubble(
    AssessmentQuestion question,
    int detectedOption,
  ) {
    return gradeMcq(question, detectedOption);
  }

  GradingResult gradeResponse(
    AssessmentQuestion question,
    StudentResponse response, {
    List<String>? expectedKeywords,
  }) {
    switch (question.type) {
      case QuestionType.mcq:
        if (response.selectedOption == null) {
          return const GradingResult(
            correct: false,
            confidence: 0.0,
            feedback: 'कोणतेही उत्तर निवडले नाही.',
          );
        }
        return gradeMcq(question, int.parse(response.selectedOption!));

      case QuestionType.fillBlank:
        return gradeFillBlank(question, response.spokenAnswer ?? '');

      case QuestionType.oral:
        return gradeKeywordSpotter(
          question,
          response.spokenAnswer ?? '',
          expectedKeywords: expectedKeywords ?? question.keywords,
        );

      case QuestionType.bubbleSheet:
        if (response.selectedOption == null) {
          return const GradingResult(
            correct: false,
            confidence: 0.0,
            feedback: 'बबल शीटमध्ये उत्तर आढळले नाही.',
          );
        }
        return gradeOcrBubble(question, int.parse(response.selectedOption!));
    }
  }

  double computeAverageMastery(List<StudentResponse> responses) {
    if (responses.isEmpty) return 0.0;
    final correctCount = responses.where((r) => r.correct).length;
    return correctCount / responses.length;
  }

  Map<String, double> competencyBreakdown(
    List<AssessmentQuestion> questions,
    List<StudentResponse> responses,
  ) {
    final competencyMap = <String, int>{};
    final correctMap = <String, int>{};
    final questionMap = <String, String>{};

    for (final q in questions) {
      questionMap[q.id] = q.competencyId;
    }

    for (final r in responses) {
      final compId = questionMap[r.questionId];
      if (compId == null) continue;
      competencyMap[compId] = (competencyMap[compId] ?? 0) + 1;
      if (r.correct) {
        correctMap[compId] = (correctMap[compId] ?? 0) + 1;
      }
    }

    return competencyMap.map(
      (compId, total) => MapEntry(compId, (correctMap[compId] ?? 0) / total),
    );
  }
}
