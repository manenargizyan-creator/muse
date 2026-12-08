import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/muse_avatar.dart';
import '../providers/follow_provider.dart';

class CreatorProfileScreen extends ConsumerWidget {
  const CreatorProfileScreen({super.key, required this.creator});

  final Map<String, String> creator;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final followedCreators = ref.watch(followedCreatorsProvider);
    final creatorId = creator['id']!;
    final isFollowing =
        followedCreators.valueOrNull?.contains(creatorId) ?? false;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F5FF),
      appBar: AppBar(
        title: const Text('Creator Profile'),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.text,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 20),
          Center(child: MuseAvatar(initials: creator['initials']!, size: 100)),
          const SizedBox(height: 18),
          Center(
            child: Text(
              creator['name']!,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: AppColors.text,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: Text(
              creator['profession']!,
              style: const TextStyle(fontSize: 14, color: AppColors.muted),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.purpleLight,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                creator['category']!,
                style: const TextStyle(
                  color: AppColors.purple,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 50,
            child: OutlinedButton(
              onPressed: followedCreators.isLoading
                  ? null
                  : () async {
                      try {
                        await ref
                            .read(followActionsProvider)
                            .toggleFollow(creatorId);
                        ref.invalidate(followingProfilesProvider);
                        ref.invalidate(creatorProfilesProvider);
                      } catch (error, stackTrace) {
                        FlutterError.reportError(
                          FlutterErrorDetails(
                            exception: error,
                            stack: stackTrace,
                            library: 'creator follow',
                          ),
                        );
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Could not update follow.'),
                          ),
                        );
                      }
                    },
              style: OutlinedButton.styleFrom(
                backgroundColor: isFollowing ? Colors.white : AppColors.purple,
                foregroundColor: isFollowing ? AppColors.purple : Colors.white,
                side: const BorderSide(color: AppColors.purple),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                isFollowing ? 'Following' : 'Follow',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 30),
          const Text(
            'About',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${creator['name']} is a creative '
            '${creator['profession']!.toLowerCase()} '
            'interested in ${creator['category']!.toLowerCase()}.',
            style: const TextStyle(
              fontSize: 14,
              height: 1.6,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Portfolio',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: const Column(
              children: [
                Icon(Icons.palette_outlined, size: 38, color: AppColors.purple),
                SizedBox(height: 10),
                Text(
                  'No projects published yet.',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
