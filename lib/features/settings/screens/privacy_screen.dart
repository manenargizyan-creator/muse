import 'package:flutter/material.dart';

class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  bool privateAccount = false;
  bool showActivity = true;
  bool allowMessages = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SwitchListTile(
            title: const Text('Private Account'),
            subtitle: const Text('Only approved followers can see your posts'),
            value: privateAccount,
            activeColor: const Color(0xFF8064D8),
            onChanged: (value) {
              setState(() {
                privateAccount = value;
              });
            },
          ),

          const Divider(),

          SwitchListTile(
            title: const Text('Show Activity Status'),
            subtitle: const Text('Let others see when you are active'),
            value: showActivity,
            activeColor: const Color(0xFF8064D8),
            onChanged: (value) {
              setState(() {
                showActivity = value;
              });
            },
          ),

          const Divider(),

          SwitchListTile(
            title: const Text('Allow Messages'),
            subtitle: const Text('Allow other users to send you messages'),
            value: allowMessages,
            activeColor: const Color(0xFF8064D8),
            onChanged: (value) {
              setState(() {
                allowMessages = value;
              });
            },
          ),
        ],
      ),
    );
  }
}
