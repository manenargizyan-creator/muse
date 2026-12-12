import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About Muse'), centerTitle: true),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1EDFF),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  size: 50,
                  color: Color(0xFF8064D8),
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'M U S E',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 5,
                  color: Color(0xFF8064D8),
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Create. Connect. Inspire.',
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),

              const SizedBox(height: 25),

              const Text(
                'Muse is a social platform where people can '
                'share ideas, connect with others and express '
                'their creativity.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, height: 1.6),
              ),

              const SizedBox(height: 30),

              const Text(
                'Version 1.0.0',
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),

              const SizedBox(height: 15),

              const Text(
                'Made with Flutter ❤️',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
