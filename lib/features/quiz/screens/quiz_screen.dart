import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/core/services/localization.dart';
import 'package:shikshak_setu/features/dashboard/providers/dashboard_provider.dart';
import 'package:shikshak_setu/features/quiz/providers/quiz_provider.dart';

class QuizScreen extends ConsumerWidget {
  const QuizScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(quizProvider);
    final teacher = ref.watch(teacherProvider);
    final lang = teacher.language;
    final question = state.currentQuestion;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                decoration: const BoxDecoration(color: AppColors.white),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Localization.translate('quiz_title', lang),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.slateDeep,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${Localization.translate('quiz_progress', lang)}: ${state.currentIndex + 1}/${state.questions.length}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.slateMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: state.questions.isEmpty
                            ? 0
                            : (state.currentIndex + 1) / state.questions.length,
                        color: AppColors.amber,
                        backgroundColor: AppColors.creamDark,
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (state.isComplete)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Card(
                    color: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color:
                                  state.correctCount >= state.totalAnswered ~/ 2
                                  ? AppColors.leafTint
                                  : AppColors.coralTint,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              state.correctCount >= state.totalAnswered ~/ 2
                                  ? Icons.emoji_events
                                  : Icons.trending_up,
                              color:
                                  state.correctCount >= state.totalAnswered ~/ 2
                                  ? AppColors.leaf
                                  : AppColors.coral,
                              size: 32,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            Localization.translate('quiz_complete', lang),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.slateDeep,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${state.correctCount}/${state.totalAnswered} ${Localization.translate('quiz_correct', lang)}',
                            style: const TextStyle(
                              fontSize: 16,
                              color: AppColors.slateMuted,
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () =>
                                  ref.read(quizProvider.notifier).reset(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.amber,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: Text(
                                Localization.translate('quiz_retry', lang),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
            else if (question != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Card(
                    color: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.amberTint,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              question.type.name.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.amber,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            question.stemLocal,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppColors.slateDeep,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 20),
                          ...question.options.map(
                            (opt) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: GestureDetector(
                                onTap: () {
                                  final optIndex = question.options.indexOf(
                                    opt,
                                  );
                                  ref
                                      .read(quizProvider.notifier)
                                      .submitAnswer(
                                        question.id,
                                        opt,
                                        selectedOptionIndex: optIndex >= 0
                                            ? optIndex
                                            : null,
                                      );
                                  if (state.hasNext) {
                                    ref
                                        .read(quizProvider.notifier)
                                        .nextQuestion();
                                  } else {
                                    ref
                                        .read(quizProvider.notifier)
                                        .completeQuiz();
                                  }
                                },
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color:
                                        state.studentAnswers[question.id] == opt
                                        ? AppColors.amberTint
                                        : AppColors.cream,
                                    borderRadius: BorderRadius.circular(12),
                                    border:
                                        state.studentAnswers[question.id] == opt
                                        ? Border.all(
                                            color: AppColors.amber,
                                            width: 1.5,
                                          )
                                        : null,
                                  ),
                                  child: Text(
                                    opt,
                                    style: TextStyle(
                                      fontSize: 15,
                                      color:
                                          state.studentAnswers[question.id] ==
                                              opt
                                          ? AppColors.amber
                                          : AppColors.slateDeep,
                                      fontWeight:
                                          state.studentAnswers[question.id] ==
                                              opt
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 90)),
          ],
        ),
      ),
    );
  }
}
