import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:muse_app/features/auth/providers/settings_provider.dart';
import 'package:muse_app/core/localization/app_localizations.dart';

class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});

  String _t(AppLanguage lang, String en, String hy, String ru) {
    switch (lang) {
      case AppLanguage.english:
        return en;
      case AppLanguage.armenian:
        return hy;
      case AppLanguage.russian:
        return ru;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final lang = AppLocalizations.of(context).currentLanguage;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_t(lang, 'Appearance', 'Արտաքին տեսք', 'Внешний вид')),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            _t(lang, 'Choose your theme', 'Ընտրիր թեման', 'Выберите тему'),
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            _t(
              lang,
              'Customize how Muse looks on your device.',
              'Փոխիր Muse հավելվածի արտաքին տեսքը։',
              'Настройте внешний вид приложения Muse.',
            ),
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 24),

          Card(
            child: Column(
              children: [
                RadioListTile<AppThemeMode>(
                  value: AppThemeMode.light,
                  groupValue: settings.themeMode,
                  onChanged: (value) {
                    if (value != null) {
                      notifier.changeTheme(value);
                    }
                  },
                  secondary: const Icon(Icons.light_mode_outlined),
                  title: Text(
                    _t(lang, 'Light Mode', 'Բաց ռեժիմ', 'Светлая тема'),
                  ),
                  subtitle: Text(
                    _t(
                      lang,
                      'Bright and clean appearance',
                      'Լուսավոր և բաց տեսք',
                      'Светлый и чистый интерфейс',
                    ),
                  ),
                  activeColor: colors.primary,
                ),
                Divider(height: 1, color: colors.outlineVariant),
                RadioListTile<AppThemeMode>(
                  value: AppThemeMode.dark,
                  groupValue: settings.themeMode,
                  onChanged: (value) {
                    if (value != null) {
                      notifier.changeTheme(value);
                    }
                  },
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: Text(
                    _t(lang, 'Dark Mode', 'Մուգ ռեժիմ', 'Тёмная тема'),
                  ),
                  subtitle: Text(
                    _t(
                      lang,
                      'Comfortable dark appearance',
                      'Հարմարավետ մուգ տեսք',
                      'Комфортный тёмный интерфейс',
                    ),
                  ),
                  activeColor: colors.primary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
