import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/story.dart';
import '../providers/story_provider.dart';
import '../providers/story_upload_provider.dart';

class StoryViewerScreen extends ConsumerStatefulWidget {
  final Story story;
  final bool isMyStory;

  const StoryViewerScreen({
    super.key,
    required this.story,
    this.isMyStory = false,
  });

  @override
  ConsumerState<StoryViewerScreen> createState() => _StoryViewerScreenState();
}

class _StoryViewerScreenState extends ConsumerState<StoryViewerScreen> {
  bool _isDeleting = false;

  String _formatRemainingTime() {
    final remaining = widget.story.remainingTime;

    if (remaining == Duration.zero) {
      return 'Expired';
    }

    final hours = remaining.inHours;
    final minutes = remaining.inMinutes % 60;

    return '${hours}h ${minutes}m left';
  }

  Future<void> _deleteStory() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Story?'),
          content: const Text(
            'Are you sure you want to delete this Story? '
            'This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _isDeleting = true;
    });

    try {
      final storyService = ref.read(storyServiceProvider);
      final uploadService = ref.read(storyUploadServiceProvider);

      // Նախ ստուգվում է սեփականության իրավունքը և ջնջվում է Firestore գրառումը։
      await storyService.deleteStory(widget.story.id);

      // Այնուհետև ջնջվում է նկարը Firebase Storage-ից։
      await uploadService.deleteStoryImage(widget.story.imageUrl);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Story deleted successfully.')),
      );

      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not delete Story: $error')));
    } finally {
      if (mounted) {
        setState(() {
          _isDeleting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            widget.story.imageUrl,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return const Center(
                child: Icon(
                  Icons.broken_image_outlined,
                  color: Colors.white,
                  size: 60,
                ),
              );
            },
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;

              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            },
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundImage:
                            widget.story.userPhotoUrl != null &&
                                widget.story.userPhotoUrl!.isNotEmpty
                            ? NetworkImage(widget.story.userPhotoUrl!)
                            : null,
                        child:
                            widget.story.userPhotoUrl == null ||
                                widget.story.userPhotoUrl!.isEmpty
                            ? Text(
                                widget.story.userName.isNotEmpty
                                    ? widget.story.userName[0].toUpperCase()
                                    : '?',
                              )
                            : null,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          widget.story.userName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        _formatRemainingTime(),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 12),
                      IconButton(
                        onPressed: _isDeleting
                            ? null
                            : () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                if (widget.isMyStory)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 30),
                    child: TextButton.icon(
                      onPressed: _isDeleting ? null : _deleteStory,
                      icon: _isDeleting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(
                              Icons.delete_outline,
                              color: Colors.white,
                            ),
                      label: Text(
                        _isDeleting ? 'Deleting...' : 'Delete Story',
                        style: const TextStyle(color: Colors.white),
                      ),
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
