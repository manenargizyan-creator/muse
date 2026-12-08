import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/story.dart';
import '../services/story_service.dart';

final storyServiceProvider = Provider<StoryService>((ref) {
  return StoryService();
});

final activeStoriesProvider = StreamProvider<List<Story>>((ref) {
  final storyService = ref.watch(storyServiceProvider);

  return storyService.getActiveStories();
});
