import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/muse_avatar.dart';
import '../../../core/localization/app_localizations.dart';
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

  String _professionLabel(AppLocalizations l10n, String profession) {
    switch (profession) {
      case 'Digital artist':
        return l10n.digitalArtist;
      case 'Graphic designer':
        return l10n.graphicDesigner;
      case 'Photographer':
        return l10n.photographer;
      case 'Music producer':
        return l10n.musicProducer;
      case 'Developer':
        return l10n.developer;
      case 'Creative writer':
        return l10n.creativeWriter;
      default:
        return profession;
    }
  }

  String _categoryLabel(AppLocalizations l10n, String category) {
    switch (category) {
      case 'Art':
        return l10n.artCategory;
      case 'Design':
        return l10n.designCategory;
      case 'Photography':
        return l10n.photographyCategory;
      case 'Music':
        return l10n.musicCategory;
      case 'Technology':
        return l10n.technologyCategory;
      case 'Writing':
        return l10n.writingCategory;
      default:
        return category;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final followedCreators = ref.watch(followedCreatorsProvider);

    final followingList = creators
        .where((creator) => followedCreators.contains(creator['name']))
        .toList();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          l10n.myFollowing,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: theme.cardColor,
        foregroundColor: theme.colorScheme.onSurface,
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
                    Text(
                      l10n.noCreatorsYet,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.discoverAndFollow,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () => context.go('/'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.purple,
                      ),
                      child: Text(l10n.exploreCreators),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  l10n.followingCreatorsCount(followingList.length),
                  style: TextStyle(
                    fontSize: 14,
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                ...followingList.map(
                  (creator) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: theme.dividerColor),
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
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _professionLabel(
                                    l10n,
                                    creator['profession']!,
                                  ),
                                  style: TextStyle(
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _categoryLabel(l10n, creator['category']!),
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
                          tooltip: l10n.unfollow,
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
