import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/muse_avatar.dart';
import '../../../core/widgets/muse_button.dart';

final profileStreamProvider =
    StreamProvider.family<DocumentSnapshot<Map<String, dynamic>>, String>((
      ref,
      uid,
    ) {
      return FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .snapshots();
    });

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Center(child: Text('Please log in to view your profile.'));
    }

    final profileAsync = ref.watch(profileStreamProvider(user.uid));

    return profileAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) =>
          const Center(child: Text('Could not load profile.')),
      data: (snapshot) {
        if (!snapshot.exists || snapshot.data() == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              context.go('/complete-profile');
            }
          });

          return const Center(child: CircularProgressIndicator());
        }

        final data = snapshot.data()!;

        final name = data['name'] as String? ?? 'User';
        final username = data['username'] as String? ?? '';
        final bio = data['bio'] as String? ?? '';
        final photoUrl = data['photoUrl'] as String?;

        final followersCount = data['followersCount'] ?? 0;
        final followingCount = data['followingCount'] ?? 0;

        final initials = name.trim().isNotEmpty
            ? name.trim()[0].toUpperCase()
            : 'U';

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  const Text(
                    'My profile',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: AppColors.text,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Settings',
                    onPressed: () {
                      context.push('/settings');
                    },
                    icon: const Icon(Icons.settings_outlined),
                  ),
                ],
              ),
              const SizedBox(height: 25),
              Center(
                child: photoUrl != null && photoUrl.isNotEmpty
                    ? CircleAvatar(
                        radius: 46,
                        backgroundImage: NetworkImage(photoUrl),
                      )
                    : MuseAvatar(initials: initials, size: 92),
              ),
              const SizedBox(height: 14),
              Center(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: AppColors.text,
                  ),
                ),
              ),
              if (username.isNotEmpty) ...[
                const SizedBox(height: 5),
                Center(
                  child: Text(
                    '@$username',
                    style: const TextStyle(color: AppColors.muted),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const _ProfileStat(number: '0', label: 'Posts'),
                  const SizedBox(width: 35),
                  _ProfileStat(number: '$followersCount', label: 'Followers'),
                  const SizedBox(width: 35),
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      context.push('/following');
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(5),
                      child: _ProfileStat(
                        number: '$followingCount',
                        label: 'Following',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // Edit Profile button
              MuseButton(
                text: 'Edit profile',
                onPressed: () {
                  context.push('/edit-profile');
                },
              ),

              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () {
                  context.push('/following');
                },
                icon: const Icon(Icons.people_outline_rounded),
                label: const Text('My Following'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.purple,
                  side: const BorderSide(color: AppColors.purple),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'About me',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                bio.isNotEmpty ? bio : 'No bio added yet.',
                style: const TextStyle(color: AppColors.muted, height: 1.6),
              ),
              const SizedBox(height: 25),
              const Text(
                'My portfolio',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.1,
                children: List.generate(
                  4,
                  (index) => Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: const LinearGradient(
                        colors: [Color(0xFFE8DEFF), Color(0xFFDCEBFF)],
                      ),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.image_outlined,
                        size: 38,
                        color: AppColors.purple,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.number, required this.label});

  final String number;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          number,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
      ],
    );
  }
}
