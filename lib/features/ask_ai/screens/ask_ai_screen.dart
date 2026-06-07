import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/core/services/localization.dart';
import 'package:shikshak_setu/features/ask_ai/providers/ask_ai_provider.dart';
import 'package:shikshak_setu/features/ask_ai/widgets/voice_query_bar.dart';
import 'package:shikshak_setu/features/ask_ai/widgets/module_result_card.dart';
import 'package:shikshak_setu/features/ask_ai/widgets/ai_reasoning_chip.dart';
import 'package:shikshak_setu/features/ask_ai/widgets/previous_queries.dart';
import 'package:shikshak_setu/features/dashboard/providers/dashboard_provider.dart';

class AskAIScreen extends ConsumerWidget {
  const AskAIScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(askAIProvider);
    final teacher = ref.watch(teacherProvider);
    final lang = teacher.language;
    final textController = TextEditingController(text: state.query);

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
              decoration: const BoxDecoration(color: AppColors.white),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Localization.translate('ask_ai_title', lang),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.slateDeep,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    Localization.translate('ask_ai_sub', lang, [lang]),
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.slateMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: textController,
                            onChanged: (v) =>
                                ref.read(askAIProvider.notifier).updateQuery(v),
                            decoration: InputDecoration(
                              hintText: Localization.translate(
                                'ask_ai_text_place',
                                lang,
                              ),
                              filled: true,
                              fillColor: AppColors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                            ),
                            maxLines: 3,
                            minLines: 1,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (v) =>
                                ref.read(askAIProvider.notifier).submitQuery(v),
                          ),
                        ),
                        const SizedBox(width: 10),
                        GestureDetector(
                          onTap: () => ref
                              .read(askAIProvider.notifier)
                              .submitQuery(textController.text),
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppColors.amber,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.arrow_upward,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    VoiceQueryBar(
                      isListening: state.isListening,
                      onStart: () =>
                          ref.read(askAIProvider.notifier).startListening(),
                      onResult: (r) =>
                          ref.read(askAIProvider.notifier).stopListening(r),
                    ),
                    if (state.isLoading) ...[
                      const SizedBox(height: 16),
                      const Card(
                        color: AppColors.white,
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 100,
                                height: 20,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: AppColors.creamDark,
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                height: 14,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: AppColors.creamDark,
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 8),
                              SizedBox(
                                width: 200,
                                height: 14,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: AppColors.creamDark,
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (state.responseText != null) ...[
                      const SizedBox(height: 20),
                      AiReasoningChip(
                        response: state.responseText!,
                        lang: lang,
                        onClear: () =>
                            ref.read(askAIProvider.notifier).clearResponse(),
                      ),
                    ],
                    if (state.recommendedModules.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        Localization.translate(
                          'ask_ai_recommended_reading',
                          lang,
                        ),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.slateDeep,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...state.recommendedModules.map(
                        (m) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: ModuleResultCard(module: m, lang: lang),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    PreviousQueries(
                      queries: state.recentQueries,
                      lang: lang,
                      onTap: (q) =>
                          ref.read(askAIProvider.notifier).submitQuery(q),
                    ),
                    const SizedBox(height: 90),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
