import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shikshak_setu/core/services/gemini_service.dart';
import 'package:shikshak_setu/data/models/module_model.dart';
import 'package:shikshak_setu/data/mock/mock_data.dart';

class AskAIState {
  final String query;
  final bool isLoading;
  final String? responseText;
  final List<Module> recommendedModules;
  final List<String> recentQueries;
  final bool isListening;

  const AskAIState({
    this.query = '',
    this.isLoading = false,
    this.responseText,
    this.recommendedModules = const [],
    this.recentQueries = MockData.recentQueries,
    this.isListening = false,
  });

  AskAIState copyWith({
    String? query,
    bool? isLoading,
    String? responseText,
    List<Module>? recommendedModules,
    List<String>? recentQueries,
    bool? isListening,
  }) {
    return AskAIState(
      query: query ?? this.query,
      isLoading: isLoading ?? this.isLoading,
      responseText: responseText,
      recommendedModules: recommendedModules ?? this.recommendedModules,
      recentQueries: recentQueries ?? this.recentQueries,
      isListening: isListening ?? this.isListening,
    );
  }
}

class AskAINotifier extends StateNotifier<AskAIState> {
  AskAINotifier() : super(const AskAIState());

  void startListening() => state = state.copyWith(isListening: true);

  void stopListening(String result) {
    state = state.copyWith(isListening: false, query: result);
    submitQuery(result);
  }

  void updateQuery(String text) => state = state.copyWith(query: text);

  void clearResponse() =>
      state = state.copyWith(responseText: null, recommendedModules: const []);

  Future<void> submitQuery(String text) async {
    if (text.trim().isEmpty) return;

    final queries = [text, ...state.recentQueries].take(5).toList();
    state = state.copyWith(
      query: text,
      isLoading: true,
      responseText: null,
      recommendedModules: const [],
      recentQueries: queries,
    );

    try {
      final response = await GeminiService.askTeacherAssistant(
        question: text,
        teacherLanguage: 'Marathi',
        grades: ['Grade 1', 'Grade 2', 'Grade 3', 'Grade 4', 'Grade 5'],
      );
      List<Module> modules = [];
      try {
        modules = await GeminiService.getModuleRecommendations(
          query: text,
          language: 'Marathi',
          grade: 'Grade 5',
          subject: 'Maths',
        );
      } catch (_) {}
      state = state.copyWith(
        isLoading: false,
        responseText: response,
        recommendedModules: modules,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        responseText:
            'संभाषण करताना समस्या आली. कृपया आपले इंटरनेट तपासा किंवा पुन्हा प्रयत्न करा.',
      );
    }
  }
}

final askAIProvider = StateNotifierProvider<AskAINotifier, AskAIState>(
  (ref) => AskAINotifier(),
);
