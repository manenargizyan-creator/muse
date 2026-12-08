import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/youtube_short.dart';
import '../services/youtube_shorts_service.dart';

final youtubeShortsServiceProvider = Provider<YouTubeShortsService>((ref) {
  final service = YouTubeShortsService();
  ref.onDispose(service.close);
  return service;
});

final youtubeShortsProvider =
    FutureProvider.family<List<YouTubeShort>, String>((ref, category) {
  return ref.watch(youtubeShortsServiceProvider).fetchShorts(category);
});
