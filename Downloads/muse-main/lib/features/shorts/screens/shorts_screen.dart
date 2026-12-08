import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../../core/theme/app_colors.dart';
import '../models/youtube_short.dart';
import '../providers/youtube_shorts_provider.dart';
import '../services/youtube_shorts_service.dart';

class ShortsScreen extends ConsumerStatefulWidget {
  const ShortsScreen({super.key});

  @override
  ConsumerState<ShortsScreen> createState() => _ShortsScreenState();
}

class _ShortsScreenState extends ConsumerState<ShortsScreen> {
  static const _categories = [
    'All',
    'Sports',
    'Gaming',
    'Music',
    'Comedy',
    'News',
    'Art',
    'Technology',
  ];

  String _selectedCategory = 'All';
  int _activeIndex = 0;

  @override
  Widget build(BuildContext context) {
    final shortsAsync = ref.watch(youtubeShortsProvider(_selectedCategory));

    return SafeArea(
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 12, 20, 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Shorts',
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 27,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = _categories[index];
                final selected = category == _selectedCategory;

                return ChoiceChip(
                  label: Text(category),
                  selected: selected,
                  onSelected: (_) {
                    setState(() {
                      _selectedCategory = category;
                      _activeIndex = 0;
                    });
                  },
                  selectedColor: AppColors.purpleLight,
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color: selected ? AppColors.purple : AppColors.text,
                    fontWeight: FontWeight.w700,
                  ),
                  side: BorderSide(
                    color: selected ? AppColors.purple : AppColors.border,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: shortsAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.purple),
              ),
              error: (error, stackTrace) => _ShortsError(
                message: error is YouTubeApiException
                    ? error.message
                    : 'Could not load Shorts. Check your connection and try again.',
                onRetry: () {
                  ref.invalidate(youtubeShortsProvider(_selectedCategory));
                },
              ),
              data: (shorts) => shorts.isEmpty
                  ? const _EmptyShorts()
                  : PageView.builder(
                      key: ValueKey(_selectedCategory),
                      scrollDirection: Axis.vertical,
                      itemCount: shorts.length,
                      onPageChanged: (index) {
                        setState(() => _activeIndex = index);
                      },
                      itemBuilder: (context, index) {
                        return _YouTubeShortPage(
                          key: ValueKey(shorts[index].id),
                          short: shorts[index],
                          isActive: index == _activeIndex,
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _YouTubeShortPage extends StatefulWidget {
  const _YouTubeShortPage({
    super.key,
    required this.short,
    required this.isActive,
  });

  final YouTubeShort short;
  final bool isActive;

  @override
  State<_YouTubeShortPage> createState() => _YouTubeShortPageState();
}

class _YouTubeShortPageState extends State<_YouTubeShortPage> {
  late final YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.short.id,
      autoPlay: widget.isActive,
      params: const YoutubePlayerParams(
        mute: true,
        showControls: true,
        showFullscreenButton: true,
      ),
    );
  }

  @override
  void didUpdateWidget(covariant _YouTubeShortPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive == oldWidget.isActive) return;

    if (widget.isActive) {
      _controller.playVideo();
    } else {
      _controller.pauseVideo();
    }
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 9 / 16,
              child: YoutubePlayer(
                controller: _controller,
                aspectRatio: 9 / 16,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.short.channelTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.short.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.text, height: 1.3),
              ),
              if (widget.short.viewCount != null) ...[
                const SizedBox(height: 4),
                Text(
                  '${_formatViews(widget.short.viewCount!)} views · YouTube',
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  String _formatViews(int count) {
    if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
    return '$count';
  }
}

class _ShortsError extends StatelessWidget {
  const _ShortsError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.video_library_outlined,
              size: 48,
              color: AppColors.purple,
            ),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.text, height: 1.4),
            ),
            const SizedBox(height: 12),
            TextButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}

class _EmptyShorts extends StatelessWidget {
  const _EmptyShorts();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(28),
        child: Text(
          'No public Shorts tagged #Shorts were found in this category.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted, height: 1.4),
        ),
      ),
    );
  }
}
