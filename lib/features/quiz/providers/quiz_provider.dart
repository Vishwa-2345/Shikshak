import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shikshak_setu/data/models/assessment_question.dart';
import 'package:shikshak_setu/data/models/adaptive_session.dart';
import 'package:shikshak_setu/agents/assessment/grader.dart';

class QuizState {
  final List<AssessmentQuestion> questions;
  final int currentIndex;
  final Map<String, String> studentAnswers;
  final Map<String, bool> gradedResults;
  final bool isComplete;
  final MasteryState? currentMastery;

  const QuizState({
    this.questions = const [],
    this.currentIndex = 0,
    this.studentAnswers = const {},
    this.gradedResults = const {},
    this.isComplete = false,
    this.currentMastery,
  });

  AssessmentQuestion? get currentQuestion =>
      currentIndex < questions.length ? questions[currentIndex] : null;

  bool get hasNext => currentIndex < questions.length - 1;

  int get correctCount => gradedResults.values.where((c) => c).length;

  int get totalAnswered => gradedResults.length;

  QuizState copyWith({
    List<AssessmentQuestion>? questions,
    int? currentIndex,
    Map<String, String>? studentAnswers,
    Map<String, bool>? gradedResults,
    bool? isComplete,
    MasteryState? currentMastery,
  }) {
    return QuizState(
      questions: questions ?? this.questions,
      currentIndex: currentIndex ?? this.currentIndex,
      studentAnswers: studentAnswers ?? this.studentAnswers,
      gradedResults: gradedResults ?? this.gradedResults,
      isComplete: isComplete ?? this.isComplete,
      currentMastery: currentMastery ?? this.currentMastery,
    );
  }
}

class QuizNotifier extends StateNotifier<QuizState> {
  final Grader _grader;

  QuizNotifier(this._grader) : super(const QuizState());

  void loadQuestions(List<AssessmentQuestion> questions) {
    state = state.copyWith(
      questions: questions,
      currentIndex: 0,
      studentAnswers: {},
      gradedResults: {},
      isComplete: false,
    );
  }

  GradingResult submitAnswer(
    String questionId,
    String answer, {
    int? selectedOptionIndex,
  }) {
    final question = state.questions.firstWhere(
      (q) => q.id == questionId,
      orElse: () => throw StateError('Question $questionId not found'),
    );

    GradingResult gradeResult;
    if (selectedOptionIndex != null) {
      gradeResult = _grader.gradeMcq(question, selectedOptionIndex);
    } else {
      gradeResult = _grader.gradeFillBlank(question, answer);
    }

    final answers = Map<String, String>.from(state.studentAnswers)
      ..[questionId] = answer;
    final graded = Map<String, bool>.from(state.gradedResults)
      ..[questionId] = gradeResult.correct;
    state = state.copyWith(studentAnswers: answers, gradedResults: graded);
    return gradeResult;
  }

  void nextQuestion() {
    if (state.hasNext) {
      state = state.copyWith(currentIndex: state.currentIndex + 1);
    }
  }

  void completeQuiz({MasteryState? mastery}) {
    state = state.copyWith(isComplete: true, currentMastery: mastery);
  }

  void reset() {
    state = const QuizState();
  }
}

final quizProvider = StateNotifierProvider<QuizNotifier, QuizState>(
  (ref) => QuizNotifier(Grader()),
);
