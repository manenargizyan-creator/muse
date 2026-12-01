import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/muse_avatar.dart';
import '../providers/follow_provider.dart';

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

  List<Map<String, String>> get filteredCreators {
    final query = searchController.text.trim().toLowerCase();

    return creators.where((creator) {
      final name = creator['name']!.toLowerCase();
      final profession = creator['profession']!.toLowerCase();
      final category = creator['category']!.toLowerCase();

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

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visibleCreators = filteredCreators;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Explore',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Discover people, ideas and creative work.',
            style: TextStyle(color: AppColors.muted, fontSize: 14),
          ),
          const SizedBox(height: 22),

          // Search
          TextField(
            controller: searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search creators or professions',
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

          // Categories
          const Text(
            'Categories',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 12),

          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = categories[index];
                final isSelected = selectedCategory == category;

                return ChoiceChip(
                  label: Text(category),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (!selected) return;

                    setState(() {
                      selectedCategory = category;
                    });
                  },
                  selectedColor: AppColors.purpleLight,
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color: isSelected ? AppColors.purple : AppColors.text,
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

          // Community banner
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
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Find your creative community',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Meet creators, share ideas and discover '
                  'new collaborations.',
                  style: TextStyle(color: Colors.white, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),

          // Creators section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Creators to discover',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                ),
              ),
              Text(
                '${visibleCreators.length} creators',
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (visibleCreators.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 30),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.search_off_rounded,
                      size: 42,
                      color: AppColors.muted,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'No creators found.',
                      style: TextStyle(
                        color: AppColors.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Try another search or category.',
                      style: TextStyle(color: AppColors.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
            )
          else
            ...visibleCreators.map((creator) => _CreatorCard(creator: creator)),
        ],
      ),
    );
  }
}

class _CreatorCard extends ConsumerWidget {
  const _CreatorCard({required this.creator});

  final Map<String, String> creator;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final creatorId = creator['name']!;
    final followedCreators = ref.watch(followedCreatorsProvider);
    final isFollowing = followedCreators.contains(creatorId);

    return Container(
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
                    const SizedBox(height: 5),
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
          ),

          const SizedBox(width: 8),

          OutlinedButton(
            onPressed: () {
              ref
                  .read(followedCreatorsProvider.notifier)
                  .toggleFollow(creatorId);
            },
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              foregroundColor: isFollowing ? AppColors.purple : Colors.white,
              backgroundColor: isFollowing ? Colors.white : AppColors.purple,
              side: const BorderSide(color: AppColors.purple),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              isFollowing ? 'Following' : 'Follow',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
