import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:muse_app/features/shorts/services/youtube_shorts_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const identityChannel =
      MethodChannel('com.example.muse_app/android_identity');

  test('returns embedded Shorts matching category and duration filters',
      () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(identityChannel, (call) async {
      expect(call.method, 'getIdentity');
      return {
        'packageName': 'com.example.muse_app',
        'certificateSha1': '0123456789ABCDEF0123456789ABCDEF01234567',
      };
    });
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(identityChannel, null);
    });

    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);

      if (request.url.path.endsWith('/search')) {
        return http.Response(
          jsonEncode({
            'items': [
              {
                'id': {'videoId': 'valid'},
              },
              {
                'id': {'videoId': 'too-long'},
              },
              {
                'id': {'videoId': 'unmarked'},
              },
            ],
          }),
          200,
        );
      }

      return http.Response(
        jsonEncode({
          'items': [
            _video('valid', duration: 'PT2M30S', description: '#Shorts'),
            _video('too-long', duration: 'PT3M1S', description: '#Shorts'),
            _video('unmarked', duration: 'PT1M', description: 'A regular clip'),
          ],
        }),
        200,
      );
    });
    final service = YouTubeShortsService(client: client, apiKey: 'test-key');
    addTearDown(service.close);

    final shorts = await service.fetchShorts('Gaming');

    expect(shorts.map((short) => short.id), ['valid']);
    expect(requests.first.url.queryParameters['q'], '#shorts Gaming');
    expect(shorts.single.viewCount, 1234);
    for (final request in requests) {
      expect(
        request.headers['X-Android-Package'],
        'com.example.muse_app',
      );
      expect(
        request.headers['X-Android-Cert'],
        '0123456789ABCDEF0123456789ABCDEF01234567',
      );
    }
  });
}

Map<String, dynamic> _video(
  String id, {
  required String duration,
  required String description,
}) {
  return {
    'id': id,
    'snippet': {
      'title': 'A real short',
      'description': description,
      'channelTitle': 'YouTube creator',
      'thumbnails': {
        'high': {'url': 'https://example.test/thumbnail.jpg'},
      },
    },
    'contentDetails': {'duration': duration},
    'statistics': {'viewCount': '1234'},
    'status': {'embeddable': true},
  };
}
