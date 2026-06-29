import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/storage_service.dart';
import '../theme/app_colors.dart';

class SettingsState {
  final bool isDarkMode;
  final String language;

  SettingsState({required this.isDarkMode, required this.language});
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier()
      : super(SettingsState(
          isDarkMode: StorageService.darkMode,
          language: StorageService.language.isEmpty ? 'ar' : StorageService.language,
        )) {
    AppColors.setDarkMode(state.isDarkMode);
  }

  void toggleDarkMode(bool isDark) {
    StorageService.setDarkMode(isDark);
    AppColors.setDarkMode(isDark);
    state = SettingsState(isDarkMode: isDark, language: state.language);
  }

  void setLanguage(String lang) {
    StorageService.setLanguage(lang);
    state = SettingsState(isDarkMode: state.isDarkMode, language: lang);
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier();
});
