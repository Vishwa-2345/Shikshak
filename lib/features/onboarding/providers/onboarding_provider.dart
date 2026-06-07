import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shikshak_setu/core/constants/languages.dart';

class OnboardingState {
  final String selectedLanguageScript;
  final String selectedLanguageName;
  final bool isOnboardingCompleted;

  const OnboardingState({
    this.selectedLanguageScript = '',
    this.selectedLanguageName = '',
    this.isOnboardingCompleted = false,
  });

  OnboardingState copyWith({
    String? selectedLanguageScript,
    String? selectedLanguageName,
    bool? isOnboardingCompleted,
  }) {
    return OnboardingState(
      selectedLanguageScript:
          selectedLanguageScript ?? this.selectedLanguageScript,
      selectedLanguageName: selectedLanguageName ?? this.selectedLanguageName,
      isOnboardingCompleted:
          isOnboardingCompleted ?? this.isOnboardingCompleted,
    );
  }
}

class OnboardingNotifier extends StateNotifier<OnboardingState> {
  OnboardingNotifier() : super(const OnboardingState());

  void selectLanguage(LanguageConfig config) {
    state = state.copyWith(
      selectedLanguageScript: config.script,
      selectedLanguageName: config.name,
    );
  }

  void completeOnboarding() {
    state = state.copyWith(isOnboardingCompleted: true);
  }

  void reset() {
    state = const OnboardingState();
  }
}

final onboardingProvider =
    StateNotifierProvider<OnboardingNotifier, OnboardingState>((ref) {
      return OnboardingNotifier();
    });
