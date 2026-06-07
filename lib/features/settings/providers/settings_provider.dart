import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsState {
  final bool isOffline;
  final String language;

  const SettingsState({this.isOffline = false, this.language = 'English'});

  SettingsState copyWith({bool? isOffline, String? language}) {
    return SettingsState(
      isOffline: isOffline ?? this.isOffline,
      language: language ?? this.language,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier() : super(const SettingsState());

  void toggleOffline() => state = state.copyWith(isOffline: !state.isOffline);
  void setOffline(bool value) => state = state.copyWith(isOffline: value);
  void setLanguage(String lang) => state = state.copyWith(language: lang);
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>(
  (ref) => SettingsNotifier(),
);
