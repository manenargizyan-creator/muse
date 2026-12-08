import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../../firebase_options.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage _) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
}

class NotificationPushService {
  NotificationPushService._();

  static final NotificationPushService instance = NotificationPushService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFunctions _functions = FirebaseFunctions.instance;

  String? _token;
  bool _signingOut = false;
  bool _initialized = false;
  late VoidCallback _openNotificationsCallback;

  Future<void> initialize({
    required VoidCallback onNotificationOpened,
  }) async {
    if (_initialized || kIsWeb) return;
    _initialized = true;
    _openNotificationsCallback = onNotificationOpened;

    FirebaseMessaging.onMessageOpenedApp.listen(
      _openNotifications,
      onError: _reportError,
    );
    _messaging.onTokenRefresh.listen(
      (token) => unawaited(
        _registerToken(token).catchError(_reportError),
      ),
      onError: _reportError,
    );
    _auth.authStateChanges().listen(
          (user) => unawaited(
            _handleAuthChange(user).catchError(_reportError),
          ),
          onError: _reportError,
        );

    try {
      final initialMessage = await _messaging.getInitialMessage();
      if (initialMessage != null) _openNotifications(initialMessage);
    } catch (error, stackTrace) {
      _reportError(error, stackTrace);
    }
  }

  Future<void> unregisterCurrentToken() async {
    _signingOut = true;
    try {
      final user = _auth.currentUser;
      final token = _token ?? await _messaging.getToken();

      if (user != null && token != null) {
        try {
          await _functions
              .httpsCallable('unregisterPushToken')
              .call({'token': token});
        } catch (error, stackTrace) {
          _reportError(error, stackTrace);
          await _messaging.deleteToken();
        }
      }

      _token = null;
    } catch (_) {
      _signingOut = false;
      rethrow;
    }
  }

  Future<void> _handleAuthChange(User? user) async {
    if (user == null) {
      _signingOut = false;
      return;
    }
    if (_signingOut) return;

    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    if (settings.authorizationStatus == AuthorizationStatus.denied) return;

    final token = await _messaging.getToken();
    if (token != null) await _registerToken(token);
  }

  Future<void> _registerToken(String token) async {
    final user = _auth.currentUser;
    if (user == null || _signingOut) return;

    await _functions.httpsCallable('registerPushToken').call({'token': token});
    _token = token;
  }

  void _openNotifications(RemoteMessage _) {
    _openNotificationsCallback();
  }

  void _reportError(Object error, StackTrace stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'push notifications',
      ),
    );
  }
}
