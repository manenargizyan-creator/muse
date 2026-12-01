import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/story.dart';

class StoryService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  StoryService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _storiesCollection {
    return _firestore.collection('stories');
  }

  Future<void> createStory({required String imageUrl}) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Նախ պետք է մուտք գործել հաշիվ։');
    }

    final userSnapshot = await _firestore
        .collection('users')
        .doc(user.uid)
        .get();

    if (!userSnapshot.exists) {
      throw Exception('Օգտատիրոջ պրոֆիլը չի գտնվել։');
    }

    final userData = userSnapshot.data()!;
    final now = DateTime.now();

    final story = Story(
      id: '',
      userId: user.uid,
      userName: userData['name'] as String? ?? 'User',
      userPhotoUrl: userData['photoUrl'] as String?,
      imageUrl: imageUrl,
      createdAt: now,
      expiresAt: now.add(const Duration(hours: 24)),
    );

    await _storiesCollection.add(story.toMap());
  }

  Stream<List<Story>> getActiveStories() {
    return _storiesCollection
        .where('expiresAt', isGreaterThan: Timestamp.now())
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((document) => Story.fromFirestore(document))
              .where((story) => story.isActive)
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        });
  }

  Future<void> deleteStory(String storyId) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Նախ պետք է մուտք գործել հաշիվ։');
    }

    final storySnapshot = await _storiesCollection.doc(storyId).get();

    if (!storySnapshot.exists) {
      throw Exception('Story-ն չի գտնվել։');
    }

    if (storySnapshot.data()?['userId'] != user.uid) {
      throw Exception('Չես կարող ջնջել ուրիշի Story-ն։');
    }

    await _storiesCollection.doc(storyId).delete();
  }
}
