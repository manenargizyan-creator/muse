import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/muse_button.dart';

class CreateScreen extends StatefulWidget {
  const CreateScreen({super.key});

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  final TextEditingController descriptionController = TextEditingController();

  String selectedType = 'Post';

  final List<String> types = ['Post', 'Project', 'Portfolio'];

  @override
  void dispose() {
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Create',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Turn your ideas into something meaningful.',
            style: TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 25),
          const Text(
            'Choose what to create',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: types.map((type) {
              return ChoiceChip(
                label: Text(type),
                selected: selectedType == type,
                onSelected: (_) {
                  setState(() {
                    selectedType = type;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          Container(
            height: 190,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border),
            ),
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 42,
                    color: AppColors.purple,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Add your creative work',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Image upload will be added later',
                    style: TextStyle(color: AppColors.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Description',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: descriptionController,
            maxLines: 5,
            decoration: const InputDecoration(
              hintText: 'Tell us about your idea...',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 24),
          MuseButton(
            text: 'Continue',
            icon: Icons.arrow_forward_rounded,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '$selectedType creation will be connected later.',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
