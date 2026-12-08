import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final creatorProfilesProvider =
    FutureProvider<List<Map<String, String>>>((ref) async {
  final response =
      await FirebaseFunctions.instance.httpsCallable('getCreators').call();
  return _profilesFromResponse(response.data);
});

final followingProfilesProvider =
    FutureProvider<List<Map<String, String>>>((ref) async {
  final response =
      await FirebaseFunctions.instance.httpsCallable('getFollowing').call();
  return _profilesFromResponse(response.data);
});

final followedCreatorsProvider = Provider<AsyncValue<Set<String>>>((ref) {
  return ref.watch(followingProfilesProvider).whenData(
        (profiles) => profiles.map((profile) => profile['id']!).toSet(),
      );
});

final followActionsProvider = Provider<FollowActions>((ref) {
  return FollowActions();
});

class FollowActions {
  Future<bool> toggleFollow(String userId) async {
    final response = await FirebaseFunctions.instance
        .httpsCallable('toggleFollow')
        .call({'targetUserId': userId});
    final data = response.data;

    if (data is! Map || data['isFollowing'] is! bool) {
      throw const FormatException('Follow response is invalid.');
    }

    return data['isFollowing'] as bool;
  }
}

List<Map<String, String>> _profilesFromResponse(Object? response) {
  if (response is! Map || response['creators'] is! List) {
    throw const FormatException('Creator response is invalid.');
  }

  return (response['creators'] as List).map((profile) {
    if (profile is! Map) {
      throw const FormatException('Creator profile is invalid.');
    }

    return profile.map(
      (key, value) => MapEntry(key.toString(), value.toString()),
    );
  }).toList();
}
