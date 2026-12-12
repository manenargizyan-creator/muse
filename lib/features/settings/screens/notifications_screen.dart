import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:muse_app/features/auth/providers/settings_provider.dart'
    show settingsProvider;

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            SwitchListTile(
              title: const Text(
                'Push Notifications',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text('Receive notifications from Muse'),
              secondary: const Icon(
                Icons.notifications_active_outlined,
                color: Color(0xFF8064D8),
              ),
              value: settings.notificationsEnabled,
              activeColor: const Color(0xFF8064D8),
              onChanged: (value) {
                notifier.toggleNotifications(value);
              },
            ),
          ],
        ),
      ),
    );
  }
}
