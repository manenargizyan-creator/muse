import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:muse_app/features/auth/providers/settings_provider.dart';

class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Language'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Choose your language',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Select the language you want to use in Muse.',
              style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 24),

            _languageTile(
              context,
              title: 'English',
              subtitle: 'English language',
              flag: '🇬🇧',
              value: AppLanguage.english,
              selected: settings.language,
              onChanged: notifier.changeLanguage,
            ),

            const SizedBox(height: 12),

            _languageTile(
              context,
              title: 'Հայերեն',
              subtitle: 'Հայերեն լեզու',
              flag: '🇦🇲',
              value: AppLanguage.armenian,
              selected: settings.language,
              onChanged: notifier.changeLanguage,
            ),

            const SizedBox(height: 12),

            _languageTile(
              context,
              title: 'Русский',
              subtitle: 'Русский язык',
              flag: '🇷🇺',
              value: AppLanguage.russian,
              selected: settings.language,
              onChanged: notifier.changeLanguage,
            ),
          ],
        ),
      ),
    );
  }

  Widget _languageTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String flag,
    required AppLanguage value,
    required AppLanguage selected,
    required ValueChanged<AppLanguage> onChanged,
  }) {
    final colors = Theme.of(context).colorScheme;
    final isSelected = selected == value;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => onChanged(value),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? colors.primary : colors.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(flag, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: colors.onSurface,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: colors.primary)
            else
              Icon(Icons.circle_outlined, color: colors.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
