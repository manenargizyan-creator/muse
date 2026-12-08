import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/providers/auth_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const Color _background = Color(0xFFF8F7FC);
  static const Color _purple = Color(0xFF8064D8);
  static const Color _text = Color(0xFF242033);
  static const Color _muted = Color(0xFF89869A);
  static const Color _card = Colors.white;

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(authServiceProvider).signOut();
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not log out. Please try again.')),
      );
    }
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'Log out?',
            style: TextStyle(color: _text, fontWeight: FontWeight.w800),
          ),
          content: const Text(
            'Are you sure you want to log out of your Muse account?',
            style: TextStyle(color: _muted),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel', style: TextStyle(color: _muted)),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _logout(context, ref);
              },
              child: const Text(
                'Log Out',
                style: TextStyle(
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

  void _showComingSoon(BuildContext context, String title) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$title settings are coming soon.'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: _text,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Settings',
          style: TextStyle(
            color: _text,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
        children: [
          _buildHeader(),
          const SizedBox(height: 28),

          _sectionTitle('YOUR ACCOUNT'),
          const SizedBox(height: 12),
          _settingsGroup([
            _SettingsTileData(
              icon: Icons.account_circle_outlined,
              title: 'Account Center',
              subtitle: 'Personal details and account security',
              onTap: () => _showComingSoon(context, 'Account Center'),
            ),
            _SettingsTileData(
              icon: Icons.edit_outlined,
              title: 'Edit Profile',
              subtitle: 'Manage your profile information',
              onTap: () => _showComingSoon(context, 'Edit Profile'),
            ),
          ]),

          const SizedBox(height: 26),

          _sectionTitle('PREFERENCES'),
          const SizedBox(height: 12),
          _settingsGroup([
            _SettingsTileData(
              icon: Icons.notifications_none_rounded,
              title: 'Notifications',
              subtitle: 'Choose what you want to be notified about',
              onTap: () => _showComingSoon(context, 'Notifications'),
            ),
            _SettingsTileData(
              icon: Icons.lock_outline_rounded,
              title: 'Privacy',
              subtitle: 'Control your visibility and interactions',
              onTap: () => _showComingSoon(context, 'Privacy'),
            ),
            _SettingsTileData(
              icon: Icons.palette_outlined,
              title: 'Appearance',
              subtitle: 'Customize your Muse experience',
              onTap: () => _showComingSoon(context, 'Appearance'),
            ),
            _SettingsTileData(
              icon: Icons.language_rounded,
              title: 'Language',
              subtitle: 'English',
              onTap: () => _showComingSoon(context, 'Language'),
            ),
          ]),

          const SizedBox(height: 26),

          _sectionTitle('SUPPORT'),
          const SizedBox(height: 12),
          _settingsGroup([
            _SettingsTileData(
              icon: Icons.help_outline_rounded,
              title: 'Help Center',
              subtitle: 'Get help and find answers',
              onTap: () => _showComingSoon(context, 'Help Center'),
            ),
            _SettingsTileData(
              icon: Icons.info_outline_rounded,
              title: 'About Muse',
              subtitle: 'Learn more about Muse',
              onTap: () => _showComingSoon(context, 'About Muse'),
            ),
          ]),

          const SizedBox(height: 26),

          _sectionTitle('SESSION'),
          const SizedBox(height: 12),
          _settingsGroup([
            _SettingsTileData(
              icon: Icons.logout_rounded,
              title: 'Log Out',
              subtitle: 'Sign out of your account',
              iconColor: Colors.redAccent,
              titleColor: Colors.redAccent,
              showArrow: false,
              onTap: () => _showLogoutDialog(context, ref),
            ),
          ]),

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
                  'Create. Connect. Inspire.',
                  style: TextStyle(
                    color: _muted.withValues(alpha: 0.8),
                    fontSize: 11,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Version 1.0.0',
                  style: TextStyle(color: _muted, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEDE7FF), Color(0xFFE8F0FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE5DDFB)),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: _purple,
              size: 28,
            ),
          ),
          const SizedBox(width: 15),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Make Muse yours',
                  style: TextStyle(
                    color: _text,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Personalize your experience and preferences.',
                  style: TextStyle(color: _muted, fontSize: 12, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: const TextStyle(
          color: _muted,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.4,
        ),
      ),
    );
  }

  Widget _settingsGroup(List<_SettingsTileData> items) {
    return Container(
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEFEFF4)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 18,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            _SettingsTile(data: items[i]),
            if (i != items.length - 1)
              const Padding(
                padding: EdgeInsets.only(left: 62),
                child: Divider(
                  height: 1,
                  thickness: 0.7,
                  color: Color(0xFFF0EFF4),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _SettingsTileData {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? titleColor;
  final bool showArrow;

  const _SettingsTileData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconColor,
    this.titleColor,
    this.showArrow = true,
  });
}

class _SettingsTile extends StatelessWidget {
  final _SettingsTileData data;

  const _SettingsTile({required this.data});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: data.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: data.iconColor == null
                      ? const Color(0xFFF1EDFF)
                      : const Color(0xFFFFEEEE),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  data.icon,
                  color: data.iconColor ?? const Color(0xFF8064D8),
                  size: 21,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.title,
                      style: TextStyle(
                        color: data.titleColor ?? const Color(0xFF242033),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      data.subtitle,
                      style: const TextStyle(
                        color: Color(0xFF89869A),
                        fontSize: 11,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              if (data.showArrow)
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFFB5B1C2),
                  size: 22,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
