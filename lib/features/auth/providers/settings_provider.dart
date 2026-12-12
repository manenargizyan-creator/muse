import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemeMode { light, dark }

enum AppLanguage { english, armenian, russian }

class SettingsState {
  final AppThemeMode themeMode;
  final bool notificationsEnabled;
  final AppLanguage language;
  final bool isLoaded;

  const SettingsState({
    this.themeMode = AppThemeMode.light,
    this.notificationsEnabled = true,
    this.language = AppLanguage.english,
    this.isLoaded = false,
  });

  SettingsState copyWith({
    AppThemeMode? themeMode,
    bool? notificationsEnabled,
    AppLanguage? language,
    bool? isLoaded,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      language: language ?? this.language,
      isLoaded: isLoaded ?? this.isLoaded,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier() : super(const SettingsState()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    final savedTheme = prefs.getString('themeMode');
    final savedLanguage = prefs.getString('language');
    final savedNotifications = prefs.getBool('notificationsEnabled');

    state = SettingsState(
      themeMode: AppThemeMode.values.firstWhere(
        (e) => e.name == savedTheme,
        orElse: () => AppThemeMode.light,
      ),
      language: AppLanguage.values.firstWhere(
        (e) => e.name == savedLanguage,
        orElse: () => AppLanguage.english,
      ),
      notificationsEnabled: savedNotifications ?? true,
      isLoaded: true,
    );
  }

  Future<void> changeTheme(AppThemeMode theme) async {
    state = state.copyWith(themeMode: theme);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('themeMode', theme.name);
  }

  Future<void> changeLanguage(AppLanguage language) async {
    state = state.copyWith(language: language);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', language.name);
  }

  Future<void> toggleNotifications(bool value) async {
    state = state.copyWith(notificationsEnabled: value);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notificationsEnabled', value);
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>(
  (ref) {
    return SettingsNotifier();
  },
);
