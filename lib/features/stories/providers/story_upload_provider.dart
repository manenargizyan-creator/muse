import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/story_upload_service.dart';

final storyUploadServiceProvider = Provider<StoryUploadService>((ref) {
  return StoryUploadService();
});
