import 'package:flutter/material.dart';

class AccountCenterScreen extends StatelessWidget {
  const AccountCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Account Center'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Your Account',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          const Text(
            'Manage your personal information and account security.',
            style: TextStyle(color: Colors.grey),
          ),

          const SizedBox(height: 25),

          _accountItem(
            icon: Icons.person_outline,
            title: 'Personal Information',
            subtitle: 'Manage your name and username',
            onTap: () {},
          ),

          _accountItem(
            icon: Icons.lock_outline,
            title: 'Password and Security',
            subtitle: 'Manage your password and security',
            onTap: () {},
          ),

          _accountItem(
            icon: Icons.email_outlined,
            title: 'Email Address',
            subtitle: 'Manage your email',
            onTap: () {},
          ),

          _accountItem(
            icon: Icons.phone_outlined,
            title: 'Phone Number',
            subtitle: 'Manage your phone number',
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _accountItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      color: const Color(0xFFF8F7FC),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF8064D8)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
