import 'dart:math';
import 'package:shikshak_setu/data/models/assessment_question.dart';
import 'package:shikshak_setu/data/models/adaptive_session.dart';

class MasteryResult {
  final double masteryProb;
  final double confidenceLower;
  final double confidenceUpper;
  final bool isMastered;
  final int questionsNeeded;

  const MasteryResult({
    required this.masteryProb,
    required this.confidenceLower,
    required this.confidenceUpper,
    required this.isMastered,
    this.questionsNeeded = 0,
  });
}

class MasteryEvaluator {
  final double masteryThreshold;
  final double confidenceLevel;

  const MasteryEvaluator({
    this.masteryThreshold = 0.8,
    this.confidenceLevel = 0.95,
  });

  MasteryResult evaluate(
    int correctCount,
    int totalCount, {
    double priorAlpha = 1.0,
    double priorBeta = 1.0,
    int minQuestions = 3,
  }) {
    if (totalCount == 0) {
      return MasteryResult(
        masteryProb: priorAlpha / (priorAlpha + priorBeta),
        confidenceLower: 0.0,
        confidenceUpper: 1.0,
        isMastered: false,
        questionsNeeded: minQuestions,
      );
    }

    final posteriorAlpha = priorAlpha + correctCount;
    final posteriorBeta = priorBeta + (totalCount - correctCount);
    final posteriorMean = posteriorAlpha / (posteriorAlpha + posteriorBeta);

    final (lower, upper) = _wilsonScore(
      correctCount.toDouble(),
      totalCount.toDouble(),
    );

    final isMastered =
        posteriorMean >= masteryThreshold && lower >= masteryThreshold - 0.1;

    final questionsNeeded = isMastered
        ? 0
        : _estimateQuestionsNeeded(posteriorAlpha, posteriorBeta);

    return MasteryResult(
      masteryProb: posteriorMean,
      confidenceLower: lower,
      confidenceUpper: upper,
      isMastered: isMastered,
      questionsNeeded: questionsNeeded,
    );
  }

  MasteryState evaluateAndUpdate(
    MasteryState currentState,
    StudentResponse response,
  ) {
    final newCorrectCount =
        currentState.correctCount + (response.correct ? 1 : 0);
    final newTotalCount = currentState.questionCount + 1;

    final result = evaluate(newCorrectCount, newTotalCount);

    var masteryProb = result.masteryProb;
    if (response.confidence < 1.0) {
      masteryProb =
          (masteryProb * response.confidence) +
          (currentState.masteryProb * (1 - response.confidence));
    }

    return currentState.copyWith(
      masteryProb: masteryProb,
      confidenceLower: result.confidenceLower,
      confidenceUpper: result.confidenceUpper,
      questionCount: newTotalCount,
      correctCount: newCorrectCount,
      lastUpdated: response.timestamp,
    );
  }

  bool shouldStopDiagnosis(
    MasteryState state,
    int minQuestions,
    int maxQuestions,
  ) {
    if (state.questionCount < minQuestions) return false;
    if (state.questionCount >= maxQuestions) return true;
    return state.masteryProb >= masteryThreshold ||
        state.confidenceLower > masteryThreshold;
  }

  String describeConfidence(double masteryProb, double confidenceLower) {
    if (masteryProb >= 0.9) return 'उच्च आत्मविश्वास';
    if (masteryProb >= 0.7) return 'मध्यम आत्मविश्वास';
    if (masteryProb >= 0.5) return 'कमी आत्मविश्वास';
    return 'अनिश्चित';
  }

  bool needsPrerequisiteReview(
    MasteryState targetState,
    MasteryState? prereqState,
  ) {
    if (prereqState == null) return true;
    return prereqState.masteryProb < masteryThreshold;
  }

  (double, double) _wilsonScore(double successes, double trials) {
    if (trials == 0) return (0.0, 1.0);
    final z = _zScore(confidenceLevel);
    final p = successes / trials;
    final denominator = 1 + (z * z / trials);
    final centre = (p + (z * z) / (2 * trials)) / denominator;
    final margin =
        z *
        sqrt((p * (1 - p) / trials) + (z * z) / (4 * trials * trials)) /
        denominator;
    return (
      (centre - margin).clamp(0.0, 1.0),
      (centre + margin).clamp(0.0, 1.0),
    );
  }

  double _zScore(double confidence) {
    if (confidence >= 0.99) return 2.576;
    if (confidence >= 0.95) return 1.96;
    if (confidence >= 0.90) return 1.645;
    return 1.0;
  }

  int _estimateQuestionsNeeded(double alpha, double beta) {
    var simulatedAlpha = alpha;
    var simulatedBeta = beta;
    var questions = 0;
    while (questions < 20) {
      final mean = simulatedAlpha / (simulatedAlpha + simulatedBeta);
      if (mean >= masteryThreshold) return questions;
      simulatedAlpha += 0.7;
      simulatedBeta += 0.3;
      questions++;
    }
    return questions;
  }
}
