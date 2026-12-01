import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final followedCreatorsProvider =
    StateNotifierProvider<FollowNotifier, Set<String>>(
      (ref) => FollowNotifier(),
    );

class FollowNotifier extends StateNotifier<Set<String>> {
  FollowNotifier() : super({}) {
    _loadFollowedCreators();
  }

  static const String _storageKey = 'followed_creators';

  Future<void> _loadFollowedCreators() async {
    final prefs = await SharedPreferences.getInstance();

    final savedCreators = prefs.getStringList(_storageKey) ?? [];

    state = savedCreators.toSet();
  }

  Future<void> toggleFollow(String creatorId) async {
    final updatedCreators = {...state};

    if (updatedCreators.contains(creatorId)) {
      updatedCreators.remove(creatorId);
    } else {
      updatedCreators.add(creatorId);
    }

    state = updatedCreators;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(_storageKey, state.toList());
  }

  bool isFollowing(String creatorId) {
    return state.contains(creatorId);
  }
}
