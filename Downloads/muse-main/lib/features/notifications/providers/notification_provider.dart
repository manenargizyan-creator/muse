import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_notification.dart';

final notificationProvider = StreamProvider<List<AppNotification>>((ref) {
  return FirebaseAuth.instance.authStateChanges().asyncExpand((user) {
    if (user == null) return Stream.value(const <AppNotification>[]);

    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((document) => _notificationFromDocument(document))
              .toList(),
        );
  });
});

final notificationActionsProvider = Provider<NotificationActions>((ref) {
  return NotificationActions();
});

class NotificationActions {
  CollectionReference<Map<String, dynamic>> _notificationsForCurrentUser() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw StateError('Sign in to manage notifications.');
    }

    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('notifications');
  }

  Future<void> markAsRead(String id) {
    return _notificationsForCurrentUser().doc(id).update({'isRead': true});
  }

  Future<void> markAllAsRead() async {
    final unread = await _notificationsForCurrentUser()
        .where('isRead', isEqualTo: false)
        .get();

    for (var offset = 0; offset < unread.docs.length; offset += 500) {
      final batch = FirebaseFirestore.instance.batch();
      final page = unread.docs.skip(offset).take(500);

      for (final document in page) {
        batch.update(document.reference, {'isRead': true});
      }

      await batch.commit();
    }
  }

  Future<void> deleteNotification(String id) {
    return _notificationsForCurrentUser().doc(id).delete();
  }
}

AppNotification _notificationFromDocument(
  QueryDocumentSnapshot<Map<String, dynamic>> document,
) {
  final data = document.data();
  final typeName = data['type'];
  final createdAt = data['createdAt'];
  final type = NotificationType.values.where((value) => value.name == typeName);

  if (type.isEmpty || createdAt is! Timestamp) {
    throw FormatException('Notification ${document.id} has invalid data.');
  }

  return AppNotification(
    id: document.id,
    userName: data['actorName'] as String,
    userInitials: data['actorInitials'] as String,
    message: data['message'] as String,
    type: type.first,
    createdAt: createdAt.toDate(),
    isRead: data['isRead'] as bool,
  );
}
