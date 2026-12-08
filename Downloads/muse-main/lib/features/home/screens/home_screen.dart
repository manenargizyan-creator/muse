import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/muse_avatar.dart';
import '../../../core/widgets/muse_section_title.dart';
import '../../explore/screens/explore_screen.dart';
import '../../content/screens/create_screen.dart';
import '../../messaging/screens/messages_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../shorts/screens/shorts_screen.dart';
import '../../notifications/providers/notification_provider.dart';
import '../../stories/providers/story_provider.dart';
import '../../stories/models/story.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  final List<Widget> pages = const [
    HomeContent(),
    ExploreScreen(),
    ShortsScreen(),
    CreateScreen(),
    MessagesScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.play_circle_outline_rounded),
            selectedIcon: Icon(Icons.play_circle_fill_rounded),
            label: 'Shorts',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline_rounded),
            selectedIcon: Icon(Icons.add_circle_rounded),
            label: 'Create',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            selectedIcon: Icon(Icons.chat_bubble_rounded),
            label: 'Messages',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class HomeContent extends StatelessWidget {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 26),
                  _buildWelcome(),
                  const SizedBox(height: 24),
                  const MuseSectionTitle(title: 'Creative circle'),
                  const SizedBox(height: 14),
                  const StoriesSection(),
                  const SizedBox(height: 28),
                  const MuseSectionTitle(
                    title: 'Your inspiration feed',
                    action: 'Latest',
                  ),
                  const SizedBox(height: 14),
                  const PostCard(
                    initials: 'AL',
                    author: 'Anna Lee',
                    profession: 'Digital artist',
                    description:
                        'Exploring new colors, forms and creative directions. '
                        'Every little detail can become inspiration.',
                    category: 'Digital Art',
                    likes: '248',
                    comments: '32',
                  ),
                  const SizedBox(height: 16),
                  const PostCard(
                    initials: 'MK',
                    author: 'Mika Kim',
                    profession: 'Graphic designer',
                    description: 'A new visual concept inspired by minimalism '
                        'and contemporary design.',
                    category: 'Design',
                    likes: '186',
                    comments: '21',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        const Text(
          'muse',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w900,
            color: AppColors.purple,
            letterSpacing: -1.5,
          ),
        ),
        const Spacer(),
        Consumer(
          builder: (context, ref, child) {
            final unreadCount = ref.watch(
              notificationProvider.select(
                (notifications) =>
                    notifications.valueOrNull
                        ?.where((item) => !item.isRead)
                        .length ??
                    0,
              ),
            );

            return Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  onPressed: () {
                    context.push('/notifications');
                  },
                  icon: const Icon(Icons.notifications_none_rounded),
                ),
                if (unreadCount > 0)
                  Positioned(
                    right: 5,
                    top: 5,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      decoration: const BoxDecoration(
                        color: Color(0xFFE85D75),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        unreadCount > 9 ? '9+' : '$unreadCount',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const MuseAvatar(initials: 'M', size: 40),
      ],
    );
  }

  Widget _buildWelcome() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Create. Connect. Inspire.',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w800,
            color: AppColors.text,
            letterSpacing: -0.7,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          'A space where creative minds grow together.',
          style: TextStyle(fontSize: 14, color: AppColors.muted),
        ),
      ],
    );
  }
}

class StoriesSection extends ConsumerWidget {
  const StoriesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storiesAsync = ref.watch(activeStoriesProvider);

    return SizedBox(
      height: 100,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _YourStoryItem(),
          const SizedBox(width: 18),
          Expanded(
            child: storiesAsync.when(
              loading: () {
                return const Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              },
              error: (error, stackTrace) {
                return Center(
                  child: Text(
                    'Stories unavailable',
                    style: TextStyle(color: AppColors.muted, fontSize: 12),
                  ),
                );
              },
              data: (stories) {
                final groupedStories = <String, Story>{};

                for (final story in stories) {
                  groupedStories.putIfAbsent(story.userId, () => story);
                }

                final userStories = groupedStories.values.toList();

                if (userStories.isEmpty) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Share your first story!',
                      style: TextStyle(color: AppColors.muted, fontSize: 12),
                    ),
                  );
                }

                return ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: userStories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 18),
                  itemBuilder: (context, index) {
                    return _StoryItem(story: userStories[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _YourStoryItem extends StatelessWidget {
  const _YourStoryItem();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        context.push('/create-story');
      },
      child: SizedBox(
        width: 62,
        child: Column(
          children: [
            Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border, width: 2),
                  ),
                  child: const MuseAvatar(initials: 'M', size: 48),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 21,
                    height: 21,
                    decoration: const BoxDecoration(
                      color: AppColors.purple,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.add, color: Colors.white, size: 16),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Your Story',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoryItem extends StatelessWidget {
  const _StoryItem({required this.story});

  final Story story;

  @override
  Widget build(BuildContext context) {
    final initials =
        story.userName.isNotEmpty ? story.userName[0].toUpperCase() : '?';

    return GestureDetector(
      onTap: () {
        context.push('/story-viewer', extra: story);
      },
      child: SizedBox(
        width: 62,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.purple, width: 2),
              ),
              child:
                  story.userPhotoUrl != null && story.userPhotoUrl!.isNotEmpty
                      ? CircleAvatar(
                          radius: 24,
                          backgroundImage: NetworkImage(story.userPhotoUrl!),
                        )
                      : MuseAvatar(initials: initials, size: 48),
            ),
            const SizedBox(height: 6),
            Text(
              story.userName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.initials,
    required this.author,
    required this.profession,
    required this.description,
    required this.category,
    required this.likes,
    required this.comments,
  });

  final String initials;
  final String author;
  final String profession;
  final String description;
  final String category;
  final String likes;
  final String comments;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              MuseAvatar(initials: initials),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      author,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                    ),
                    Text(
                      profession,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(onPressed: () {}, icon: const Icon(Icons.more_horiz)),
            ],
          ),
          const SizedBox(height: 15),
          Container(
            height: 175,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFE8DEFF),
                  Color(0xFFDCEBFF),
                  Color(0xFFD9F4EC),
                ],
              ),
            ),
            child: Center(
              child: Icon(
                Icons.palette_outlined,
                size: 58,
                color: AppColors.purple.withOpacity(0.65),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            description,
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.purpleLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              category,
              style: const TextStyle(
                color: AppColors.purple,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const Divider(height: 25, color: AppColors.border),
          Row(
            children: [
              const Icon(
                Icons.favorite_border,
                color: AppColors.muted,
                size: 20,
              ),
              const SizedBox(width: 6),
              Text(likes),
              const SizedBox(width: 20),
              const Icon(
                Icons.chat_bubble_outline,
                color: AppColors.muted,
                size: 19,
              ),
              const SizedBox(width: 6),
              Text(comments),
              const Spacer(),
              const Icon(Icons.bookmark_border, color: AppColors.muted),
            ],
          ),
        ],
      ),
    );
  }
}
