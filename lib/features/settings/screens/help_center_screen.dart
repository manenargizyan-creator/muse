import 'package:flutter/material.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help Center'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'How can we help you?',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 20),

          _helpItem(
            icon: Icons.person_outline,
            title: 'Account Problems',
            subtitle: 'Help with your account',
          ),

          _helpItem(
            icon: Icons.lock_outline,
            title: 'Login Issues',
            subtitle: 'Problems signing in',
          ),

          _helpItem(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            subtitle: 'Manage notification problems',
          ),

          _helpItem(
            icon: Icons.security_outlined,
            title: 'Privacy and Security',
            subtitle: 'Keep your account safe',
          ),

          const SizedBox(height: 25),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFF1EDFF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              children: [
                Icon(Icons.support_agent, size: 40, color: Color(0xFF8064D8)),
                SizedBox(height: 10),
                Text(
                  'Need more help?',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                ),
                SizedBox(height: 5),
                Text(
                  'Contact our support team for assistance.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _helpItem({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: const Color(0xFFF8F7FC),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF8064D8)),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
