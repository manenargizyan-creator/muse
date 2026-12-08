import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/muse_avatar.dart';
import '../providers/follow_provider.dart';

class FollowingScreen extends ConsumerWidget {
  const FollowingScreen({super.key});

  static const List<Map<String, String>> creators = [
    {
      'name': 'Anna Lee',
      'profession': 'Digital artist',
      'initials': 'AL',
      'category': 'Art',
    },
    {
      'name': 'Mika Kim',
      'profession': 'Graphic designer',
      'initials': 'MK',
      'category': 'Design',
    },
    {
      'name': 'James Smith',
      'profession': 'Photographer',
      'initials': 'JS',
      'category': 'Photography',
    },
    {
      'name': 'Ella Rose',
      'profession': 'Music producer',
      'initials': 'ER',
      'category': 'Music',
    },
    {
      'name': 'David Park',
      'profession': 'Developer',
      'initials': 'DP',
      'category': 'Technology',
    },
    {
      'name': 'Sofia White',
      'profession': 'Creative writer',
      'initials': 'SW',
      'category': 'Writing',
    },
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final followedCreators = ref.watch(followedCreatorsProvider);

    final followingList = creators
        .where((creator) => followedCreators.contains(creator['name']))
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F5FF),
      appBar: AppBar(
        title: const Text(
          'My Following',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.text,
        elevation: 0,
      ),
      body: followingList.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.people_outline_rounded,
                      size: 64,
                      color: AppColors.purple.withValues(alpha: 0.6),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'No creators yet',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Discover creative people and follow '
                      'their journey.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.muted, height: 1.5),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () => context.go('/'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.purple,
                      ),
                      child: const Text('Explore creators'),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  '${followingList.length} creators you follow',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                ...followingList.map(
                  (creator) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        MuseAvatar(initials: creator['initials']!, size: 48),
                        const SizedBox(width: 12),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              context.push('/creator', extra: creator);
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  creator['name']!,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.text,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  creator['profession']!,
                                  style: const TextStyle(
                                    color: AppColors.muted,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  creator['category']!,
                                  style: const TextStyle(
                                    color: AppColors.purple,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Unfollow',
                          onPressed: () {
                            ref
                                .read(followedCreatorsProvider.notifier)
                                .toggleFollow(creator['name']!);
                          },
                          icon: const Icon(
                            Icons.person_remove_alt_1_rounded,
                            color: AppColors.purple,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
