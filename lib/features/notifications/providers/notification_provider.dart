import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_notification.dart';

final notificationProvider =
    StateNotifierProvider<NotificationNotifier, List<AppNotification>>(
      (ref) => NotificationNotifier(),
    );

class NotificationNotifier extends StateNotifier<List<AppNotification>> {
  NotificationNotifier() : super(_initialNotifications) {
    _loadNotifications();
  }

  static const String _storageKey = 'muse_notifications';

  static final List<AppNotification> _initialNotifications = [
    AppNotification(
      id: '1',
      userName: 'Anna',
      userInitials: 'A',
      message: 'liked your artwork.',
      type: NotificationType.like,
      createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
    AppNotification(
      id: '2',
      userName: 'David',
      userInitials: 'D',
      message: 'started following you.',
      type: NotificationType.follow,
      createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
    ),
    AppNotification(
      id: '3',
      userName: 'Mariam',
      userInitials: 'M',
      message: 'commented on your post.',
      type: NotificationType.comment,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    AppNotification(
      id: '4',
      userName: 'Alex',
      userInitials: 'A',
      message: 'sent you a message.',
      type: NotificationType.message,
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    AppNotification(
      id: '5',
      userName: 'Muse Team',
      userInitials: 'M',
      message: 'Welcome to the Muse creative community!',
      type: NotificationType.system,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      isRead: true,
    ),
  ];

  int get unreadCount =>
      state.where((notification) => !notification.isRead).length;

  Future<void> _loadNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedData = prefs.getString(_storageKey);

      if (savedData == null) {
        await _saveNotifications();
        return;
      }

      final List<dynamic> decodedData = jsonDecode(savedData);

      state = decodedData
          .map((item) => _notificationFromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (error) {
      // Եթե պահպանված տվյալները վնասված են,
      // օգտագործում ենք սկզբնական ծանուցումները։
      state = _initialNotifications;
      await _saveNotifications();
    }
  }

  AppNotification _notificationFromJson(Map<String, dynamic> json) {
    final notificationType = NotificationType.values.firstWhere(
      (type) => type.name == json['type'],
      orElse: () => NotificationType.system,
    );

    return AppNotification(
      id: json['id'] as String,
      userName: json['userName'] as String,
      userInitials: json['userInitials'] as String,
      message: json['message'] as String,
      type: notificationType,
      createdAt: DateTime.parse(json['createdAt'] as String),
      isRead: json['isRead'] as bool? ?? false,
    );
  }

  Map<String, dynamic> _notificationToJson(AppNotification notification) {
    return {
      'id': notification.id,
      'userName': notification.userName,
      'userInitials': notification.userInitials,
      'message': notification.message,
      'type': notification.type.name,
      'createdAt': notification.createdAt.toIso8601String(),
      'isRead': notification.isRead,
    };
  }

  Future<void> _saveNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final encodedData = jsonEncode(state.map(_notificationToJson).toList());

      await prefs.setString(_storageKey, encodedData);
    } catch (error) {
      // Տվյալների պահպանման սխալը չի խափանում հավելվածը։
    }
  }

  void markAsRead(String id) {
    state = [
      for (final notification in state)
        if (notification.id == id)
          notification.copyWith(isRead: true)
        else
          notification,
    ];

    _saveNotifications();
  }

  void markAllAsRead() {
    state = [
      for (final notification in state) notification.copyWith(isRead: true),
    ];

    _saveNotifications();
  }

  void addNotification(AppNotification notification) {
    state = [notification, ...state];

    _saveNotifications();
  }

  void deleteNotification(String id) {
    state = state.where((notification) => notification.id != id).toList();

    _saveNotifications();
  }
}
