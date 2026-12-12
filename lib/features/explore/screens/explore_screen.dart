import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/muse_avatar.dart';
import '../../../core/localization/app_localizations.dart';
import '../providers/follow_provider.dart';

final exploreUsersProvider =
    StreamProvider<List<QueryDocumentSnapshot<Map<String, dynamic>>>>((ref) {
      final currentUserId = FirebaseAuth.instance.currentUser?.uid;

      return FirebaseFirestore.instance.collection('users').snapshots().map((
        snapshot,
      ) {
        return snapshot.docs.where((doc) => doc.id != currentUserId).toList();
      });
    });

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final TextEditingController searchController = TextEditingController();

  String selectedCategory = 'All';

  final List<String> categories = [
    'All',
    'Art',
    'Design',
    'Photography',
    'Music',
    'Writing',
    'Technology',
  ];

<<<<<<< HEAD
=======
  final List<Map<String, String>> creators = [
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

  String categoryLabel(AppLocalizations l10n, String category) {
    switch (category) {
      case 'All':
        return l10n.allCategory;
      case 'Art':
        return l10n.artCategory;
      case 'Design':
        return l10n.designCategory;
      case 'Photography':
        return l10n.photographyCategory;
      case 'Music':
        return l10n.musicCategory;
      case 'Writing':
        return l10n.writingCategory;
      case 'Technology':
        return l10n.technologyCategory;
      default:
        return category;
    }
  }

  String professionLabel(AppLocalizations l10n, String profession) {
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

  List<Map<String, String>> getFilteredCreators(AppLocalizations l10n) {
    final query = searchController.text.trim().toLowerCase();

    return creators.where((creator) {
      final name = creator['name']!.toLowerCase();
      final profession = professionLabel(
        l10n,
        creator['profession']!,
      ).toLowerCase();
      final category = categoryLabel(l10n, creator['category']!).toLowerCase();

      final matchesSearch =
          query.isEmpty ||
          name.contains(query) ||
          profession.contains(query) ||
          category.contains(query);

      final matchesCategory =
          selectedCategory == 'All' || creator['category'] == selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

>>>>>>> 8411b89 (Update project)
  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<QueryDocumentSnapshot<Map<String, dynamic>>> filterUsers(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> users,
  ) {
    final query = searchController.text.trim().toLowerCase();

    return users.where((user) {
      final data = user.data();

      final name = (data['name'] ?? '').toString().toLowerCase();
      final username = (data['username'] ?? '').toString().toLowerCase();
      final bio = (data['bio'] ?? '').toString().toLowerCase();

      final matchesSearch =
          query.isEmpty ||
          name.contains(query) ||
          username.contains(query) ||
          bio.contains(query);

      // Category filtering will be enabled when category
      // is added to user profiles.
      final userCategory = (data['category'] ?? '').toString();

      final matchesCategory =
          selectedCategory == 'All' ||
          userCategory.toLowerCase() == selectedCategory.toLowerCase();

      return matchesSearch && matchesCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
<<<<<<< HEAD
    final usersAsync = ref.watch(exploreUsersProvider);
=======
    final l10n = AppLocalizations.of(context);
    final visibleCreators = getFilteredCreators(l10n);
    final colorScheme = Theme.of(context).colorScheme;
>>>>>>> 8411b89 (Update project)

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            l10n.explore,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
<<<<<<< HEAD
          const Text(
            'Discover real people in the Muse community.',
=======
          Text(
            l10n.exploreSubtitle,
>>>>>>> 8411b89 (Update project)
            style: TextStyle(color: AppColors.muted, fontSize: 14),
          ),
          const SizedBox(height: 22),

          TextField(
            controller: searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
<<<<<<< HEAD
              hintText: 'Search people or usernames',
=======
              hintText: l10n.searchCreatorsHint,
>>>>>>> 8411b89 (Update project)
              prefixIcon: const Icon(Icons.search),
              suffixIcon: searchController.text.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        searchController.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 24),

<<<<<<< HEAD
          const Text(
            'Categories',
=======
          // Categories
          Text(
            l10n.categories,
>>>>>>> 8411b89 (Update project)
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),

          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = categories[index];
                final isSelected = selectedCategory == category;

                return ChoiceChip(
                  label: Text(categoryLabel(l10n, category)),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (!selected) return;
                    setState(() {
                      selectedCategory = category;
                    });
                  },
                  selectedColor: AppColors.purpleLight,
                  backgroundColor: colorScheme.surface,
                  labelStyle: TextStyle(
                    color: isSelected
                        ? AppColors.purple
                        : colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                  side: BorderSide(
                    color: isSelected ? AppColors.purple : AppColors.border,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 25),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.purple, AppColors.blue],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.findCreativeCommunity,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
<<<<<<< HEAD
                  'Meet real creators, share ideas and discover '
                  'new collaborations.',
                  style: TextStyle(color: Colors.white, height: 1.4),
=======
                  l10n.meetCreatorsDescription,
                  style: const TextStyle(color: Colors.white, height: 1.4),
>>>>>>> 8411b89 (Update project)
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),

<<<<<<< HEAD
          usersAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(35),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, stackTrace) => Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Icon(
                    Icons.cloud_off_outlined,
                    size: 42,
                    color: AppColors.muted,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Could not load creators.',
                    style: TextStyle(
                      color: AppColors.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    error.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
=======
          // Creators section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  l10n.creatorsToDiscover,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              Text(
                '${visibleCreators.length} ${l10n.creators}',
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (visibleCreators.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Center(
                child: Column(
                  children: [
                    const Icon(
                      Icons.search_off_rounded,
                      size: 42,
>>>>>>> 8411b89 (Update project)
                      color: AppColors.muted,
                      fontSize: 11,
                    ),
<<<<<<< HEAD
                  ),
                ],
              ),
            ),
            data: (users) {
              final visibleUsers = filterUsers(users);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'People to discover',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.text,
                          ),
                        ),
                      ),
                      Text(
                        '${visibleUsers.length} people',
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  if (visibleUsers.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 30),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.people_outline_rounded,
                              size: 45,
                              color: AppColors.muted,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'No people found yet.',
                              style: TextStyle(
                                color: AppColors.text,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Try another search or come back later.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ...visibleUsers.map(
                      (user) =>
                          _CreatorCard(userId: user.id, userData: user.data()),
                    ),
                ],
              );
            },
          ),
=======
                    const SizedBox(height: 12),
                    Text(
                      l10n.noCreatorsFound,
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      l10n.tryAnotherSearch,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...visibleCreators.map(
              (creator) => _CreatorCard(
                creator: creator,
                profession: professionLabel(l10n, creator['profession']!),
                category: categoryLabel(l10n, creator['category']!),
                l10n: l10n,
              ),
            ),
>>>>>>> 8411b89 (Update project)
        ],
      ),
    );
  }
}

class _CreatorCard extends ConsumerWidget {
<<<<<<< HEAD
  const _CreatorCard({required this.userId, required this.userData});

  final String userId;
  final Map<String, dynamic> userData;
=======
  const _CreatorCard({
    required this.creator,
    required this.profession,
    required this.category,
    required this.l10n,
  });

  final Map<String, String> creator;
  final String profession;
  final String category;
  final AppLocalizations l10n;
>>>>>>> 8411b89 (Update project)

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = (userData['name'] ?? 'Muse Creator').toString();
    final username = (userData['username'] ?? '').toString();
    final bio = (userData['bio'] ?? '').toString();
    final photoUrl = (userData['photoUrl'] ?? '').toString();

    final followedCreators = ref.watch(followedCreatorsProvider);
<<<<<<< HEAD
    final isFollowing = followedCreators.contains(userId);

    final initials = name.trim().isEmpty
        ? 'M'
        : name.trim().split(' ').take(2).map((part) => part[0]).join();
=======
    final isFollowing = followedCreators.contains(creatorId);
    final colorScheme = Theme.of(context).colorScheme;
>>>>>>> 8411b89 (Update project)

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          if (photoUrl.isNotEmpty)
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.purpleLight,
              backgroundImage: NetworkImage(photoUrl),
            )
          else
            MuseAvatar(initials: initials, size: 48),
          const SizedBox(width: 12),

          Expanded(
<<<<<<< HEAD
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
=======
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () {
                context.push('/creator', extra: creator);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      creator['name']!,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      profession,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      category,
                      style: const TextStyle(
                        color: AppColors.purple,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
>>>>>>> 8411b89 (Update project)
                ),
                if (username.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    '@$username',
                    style: const TextStyle(
                      color: AppColors.purple,
                      fontSize: 12,
                    ),
                  ),
                ],
                if (bio.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    bio,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(width: 8),

          OutlinedButton(
            onPressed: () {
              ref.read(followedCreatorsProvider.notifier).toggleFollow(userId);
            },
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              foregroundColor: isFollowing ? AppColors.purple : Colors.white,
              backgroundColor: isFollowing
                  ? colorScheme.surface
                  : AppColors.purple,
              side: const BorderSide(color: AppColors.purple),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              isFollowing ? l10n.following : l10n.follow,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
