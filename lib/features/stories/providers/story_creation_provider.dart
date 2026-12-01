import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'story_provider.dart';
import 'story_upload_provider.dart';

final storyCreationProvider =
    AsyncNotifierProvider<StoryCreationNotifier, void>(
      StoryCreationNotifier.new,
    );

class StoryCreationNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> createStory(XFile image) async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final uploadService = ref.read(storyUploadServiceProvider);
      final storyService = ref.read(storyServiceProvider);

      final imageUrl = await uploadService.uploadStoryImage(image);

      await storyService.createStory(imageUrl: imageUrl);
    });
  }
}
