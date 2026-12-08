import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:muse_app/features/shorts/services/youtube_shorts_service.dart';

void main() {
  test('returns embedded Shorts matching category and duration filters',
      () async {
    final requests = <Uri>[];
    final client = MockClient((request) async {
      requests.add(request.url);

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
    expect(requests.first.queryParameters['q'], '#shorts Gaming');
    expect(shorts.single.viewCount, 1234);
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
