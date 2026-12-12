import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_router.dart';
import '../core/theme/app_theme.dart';
import '../core/localization/app_localizations.dart';
import '../features/auth/providers/settings_provider.dart';

class MuseApp extends ConsumerWidget {
  const MuseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    final locale = switch (settings.language) {
      AppLanguage.english => const Locale('en'),
      AppLanguage.armenian => const Locale('hy'),
      AppLanguage.russian => const Locale('ru'),
    };

    return MaterialApp.router(
      title: 'Muse',
      debugShowCheckedModeBanner: false,

      theme: AppTheme.light,
      darkTheme: AppTheme.dark,

      themeMode: settings.themeMode == AppThemeMode.dark
          ? ThemeMode.dark
          : ThemeMode.light,

      locale: locale,

      supportedLocales: const [Locale('en'), Locale('hy'), Locale('ru')],

      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      routerConfig: appRouter,
    );
  }
}
