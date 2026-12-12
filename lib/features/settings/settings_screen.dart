import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:muse_app/core/widgets/settings_group.dart';
import 'package:muse_app/core/widgets/settings_tile.dart';
import 'package:muse_app/core/localization/app_localizations.dart';
import 'package:muse_app/features/auth/providers/settings_provider.dart';

import '../auth/providers/auth_provider.dart';

import 'screens/account_center_screen.dart';
import 'screens/about_screen.dart';
import 'screens/appearance_screen.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/help_center_screen.dart';
import 'screens/language_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/privacy_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const Color _purple = Color(0xFF8064D8);
  static const Color _muted = Color(0xFF89869A);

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

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(authServiceProvider).signOut();
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              AppLocalizations.of(context).currentLanguage,
              'Could not log out. Please try again.',
              'Չհաջողվեց դուրս գալ։ Փորձիր կրկին։',
              'Не удалось выйти. Попробуйте ещё раз.',
            ),
          ),
        ),
      );
    }
  }

  void _showLogoutDialog(
    BuildContext context,
    WidgetRef ref,
    AppLanguage lang,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Text(_t(lang, 'Log out?', 'Դո՞ւրս գալ', 'Выйти?')),
          content: Text(
            _t(
              lang,
              'Are you sure you want to log out of your Muse account?',
              'Վստա՞հ ես, որ ցանկանում ես դուրս գալ Muse հաշվից։',
              'Вы уверены, что хотите выйти из аккаунта Muse?',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(_t(lang, 'Cancel', 'Չեղարկել', 'Отмена')),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _logout(context, ref);
              },
              child: Text(
                _t(lang, 'Log Out', 'Դուրս գալ', 'Выйти'),
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _openScreen(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final lang = AppLocalizations.of(context).currentLanguage;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          _t(lang, 'Settings', 'Կարգավորումներ', 'Настройки'),
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
        children: [
          _buildHeader(context, lang),
          const SizedBox(height: 28),

          _sectionTitle(
            _t(lang, 'YOUR ACCOUNT', 'ՔՈ ՀԱՇԻՎԸ', 'ТВОЙ АККАУНТ'),
            colors,
          ),
          const SizedBox(height: 12),

          SettingsGroup(
            items: [
              SettingsTile(
                icon: Icons.account_circle_outlined,
                title: _t(
                  lang,
                  'Account Center',
                  'Հաշվի կենտրոն',
                  'Центр аккаунта',
                ),
                subtitle: _t(
                  lang,
                  'Personal details and account security',
                  'Անձնական տվյալներ և հաշվի անվտանգություն',
                  'Личные данные и безопасность аккаунта',
                ),
                onTap: () => _openScreen(context, const AccountCenterScreen()),
              ),
              SettingsTile(
                icon: Icons.edit_outlined,
                title: _t(
                  lang,
                  'Edit Profile',
                  'Խմբագրել պրոֆիլը',
                  'Редактировать профиль',
                ),
                subtitle: _t(
                  lang,
                  'Manage your profile information',
                  'Կառավարիր պրոֆիլիդ տվյալները',
                  'Управляйте информацией профиля',
                ),
                onTap: () => _openScreen(context, const EditProfileScreen()),
              ),
            ],
          ),

          const SizedBox(height: 26),

          _sectionTitle(
            _t(lang, 'PREFERENCES', 'ՆԱԽԸՆՏՐՈՒԹՅՈՒՆՆԵՐ', 'НАСТРОЙКИ'),
            colors,
          ),
          const SizedBox(height: 12),

          SettingsGroup(
            items: [
              SettingsTile(
                icon: Icons.notifications_none_rounded,
                title: _t(lang, 'Notifications', 'Ծանուցումներ', 'Уведомления'),
                subtitle: _t(
                  lang,
                  'Choose what you want to be notified about',
                  'Ընտրիր, թե ինչ ծանուցումներ ստանալ',
                  'Выберите, какие уведомления получать',
                ),
                onTap: () => _openScreen(context, const NotificationsScreen()),
              ),
              SettingsTile(
                icon: Icons.lock_outline_rounded,
                title: _t(
                  lang,
                  'Privacy',
                  'Գաղտնիություն',
                  'Конфиденциальность',
                ),
                subtitle: _t(
                  lang,
                  'Control your visibility and interactions',
                  'Կառավարիր տեսանելիությունդ և փոխազդեցությունները',
                  'Управляйте видимостью и взаимодействиями',
                ),
                onTap: () => _openScreen(context, const PrivacyScreen()),
              ),
              SettingsTile(
                icon: Icons.palette_outlined,
                title: _t(lang, 'Appearance', 'Արտաքին տեսք', 'Внешний вид'),
                subtitle: _t(
                  lang,
                  'Customize your Muse experience',
                  'Անհատականացրու Muse-ի տեսքը',
                  'Настройте внешний вид Muse',
                ),
                onTap: () => _openScreen(context, const AppearanceScreen()),
              ),
              SettingsTile(
                icon: Icons.language_rounded,
                title: _t(lang, 'Language', 'Լեզու', 'Язык'),
                subtitle: _t(
                  lang,
                  'Change your app language',
                  'Փոխիր հավելվածի լեզուն',
                  'Измените язык приложения',
                ),
                onTap: () => _openScreen(context, const LanguageScreen()),
              ),
            ],
          ),

          const SizedBox(height: 26),

          _sectionTitle(_t(lang, 'SUPPORT', 'ՕԳՆՈՒԹՅՈՒՆ', 'ПОДДЕРЖКА'), colors),
          const SizedBox(height: 12),

          SettingsGroup(
            items: [
              SettingsTile(
                icon: Icons.help_outline_rounded,
                title: _t(
                  lang,
                  'Help Center',
                  'Օգնության կենտրոն',
                  'Центр помощи',
                ),
                subtitle: _t(
                  lang,
                  'Get help and find answers',
                  'Ստացիր օգնություն և գտիր պատասխաններ',
                  'Получите помощь и найдите ответы',
                ),
                onTap: () => _openScreen(context, const HelpCenterScreen()),
              ),
              SettingsTile(
                icon: Icons.info_outline_rounded,
                title: _t(lang, 'About Muse', 'Muse-ի մասին', 'О Muse'),
                subtitle: _t(
                  lang,
                  'Learn more about Muse',
                  'Իմացիր ավելին Muse-ի մասին',
                  'Узнайте больше о Muse',
                ),
                onTap: () => _openScreen(context, const AboutScreen()),
              ),
            ],
          ),

          const SizedBox(height: 26),

          _sectionTitle(_t(lang, 'SESSION', 'ՀԱՇԻՎ', 'СЕАНС'), colors),
          const SizedBox(height: 12),

          SettingsGroup(
            items: [
              SettingsTile(
                icon: Icons.logout_rounded,
                title: _t(lang, 'Log Out', 'Դուրս գալ', 'Выйти'),
                subtitle: _t(
                  lang,
                  'Sign out of your account',
                  'Դուրս գալ քո հաշվից',
                  'Выйти из аккаунта',
                ),
                iconColor: Colors.redAccent,
                titleColor: Colors.redAccent,
                showArrow: false,
                onTap: () => _showLogoutDialog(context, ref, lang),
              ),
            ],
          ),

          const SizedBox(height: 30),

          Center(
            child: Column(
              children: [
                const Text(
                  'M U S E',
                  style: TextStyle(
                    color: _purple,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _t(
                    lang,
                    'Create. Connect. Inspire.',
                    'Ստեղծիր։ Միացիր։ Ոգեշնչիր։',
                    'Создавай. Общайся. Вдохновляй.',
                  ),
                  style: TextStyle(
                    color: _muted.withValues(alpha: 0.8),
                    fontSize: 11,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Version 1.0.0',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLanguage lang) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF302747), const Color(0xFF253247)]
              : [const Color(0xFFEDE7FF), const Color(0xFFE8F0FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.outline.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: _purple,
              size: 28,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _t(
                    lang,
                    'Make Muse yours',
                    'Դարձրու Muse-ը քոնը',
                    'Сделай Muse своим',
                  ),
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _t(
                    lang,
                    'Personalize your experience and preferences.',
                    'Անհատականացրու քո փորձառությունն ու նախընտրությունները։',
                    'Персонализируйте свой опыт и настройки.',
                  ),
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, ColorScheme colors) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: TextStyle(
          color: colors.onSurfaceVariant,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.4,
        ),
      ),
    );
  }
}
