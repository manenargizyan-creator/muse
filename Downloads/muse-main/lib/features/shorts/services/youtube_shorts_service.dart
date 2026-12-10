import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../models/youtube_short.dart';

class YouTubeApiException implements Exception {
  const YouTubeApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class YouTubeShortsService {
  YouTubeShortsService({http.Client? client, String? apiKey})
      : _client = client ?? http.Client(),
        _apiKey = apiKey ?? _configuredApiKey;

  static const _configuredApiKey = String.fromEnvironment('YOUTUBE_API_KEY');
  static const _apiBase = 'www.googleapis.com';
  static const _androidIdentityChannel =
      MethodChannel('com.example.muse_app/android_identity');

  final http.Client _client;
  final String _apiKey;
  Future<Map<String, String>>? _androidHeaders;

  void close() => _client.close();

  Future<List<YouTubeShort>> fetchShorts(String category) async {
    if (_apiKey.isEmpty) {
      throw const YouTubeApiException(
        'Configure a YouTube Data API key to load Shorts.',
      );
    }

    final search = await _getJson('/youtube/v3/search', {
      'part': 'snippet',
      'type': 'video',
      'videoDuration': 'short',
      'maxResults': '50',
      'order': 'relevance',
      'q': category == 'All' ? '#shorts' : '#shorts $category',
      'key': _apiKey,
    });

    final searchItems = search['items'];
    if (searchItems is! List) {
      throw const FormatException('YouTube search response is invalid.');
    }

    final videoIds = searchItems
        .whereType<Map<String, dynamic>>()
        .map((item) => item['id'])
        .whereType<Map<String, dynamic>>()
        .map((id) => id['videoId'])
        .whereType<String>()
        .toList();

    if (videoIds.isEmpty) return const [];

    final videos = await _getJson('/youtube/v3/videos', {
      'part': 'snippet,contentDetails,statistics,status',
      'id': videoIds.join(','),
      'key': _apiKey,
    });
    final videoItems = videos['items'];
    if (videoItems is! List) {
      throw const FormatException('YouTube video response is invalid.');
    }

    final videosById = <String, YouTubeShort>{};
    for (final item in videoItems.whereType<Map<String, dynamic>>()) {
      final short = _parseShort(item);
      if (short != null) videosById[short.id] = short;
    }

    return [
      for (final id in videoIds)
        if (videosById[id] case final short?) short,
    ];
  }

  Future<Map<String, dynamic>> _getJson(
    String path,
    Map<String, String> queryParameters,
  ) async {
    final headers = await _requestHeaders();
    final response = await _client
        .get(Uri.https(_apiBase, path, queryParameters), headers: headers)
        .timeout(const Duration(seconds: 20));
    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('YouTube returned an invalid response.');
    }

    if (response.statusCode != 200) {
      final apiError = decoded['error'];
      final code = apiError is Map ? apiError['code'] : null;
      if (code == 403) {
        throw const YouTubeApiException(
          'YouTube API access was denied. Check the API key and quota.',
        );
      }

      throw YouTubeApiException(
        'YouTube request failed (${response.statusCode}).',
      );
    }

    return decoded;
  }

  Future<Map<String, String>> _requestHeaders() {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return Future.value(const {});
    }

    return _androidHeaders ??= _loadAndroidHeaders();
  }

  Future<Map<String, String>> _loadAndroidHeaders() async {
    final identity = await _androidIdentityChannel
        .invokeMapMethod<String, String>('getIdentity');
    final packageName = identity?['packageName'];
    final certificateSha1 = identity?['certificateSha1'];
    if (packageName == null ||
        packageName.isEmpty ||
        certificateSha1 == null ||
        !RegExp(r'^[0-9a-fA-F]{40}$').hasMatch(certificateSha1)) {
      throw const YouTubeApiException(
        'Could not read the Android package name and signing certificate.',
      );
    }

    return {
      'X-Android-Package': packageName,
      'X-Android-Cert': certificateSha1,
    };
  }

  YouTubeShort? _parseShort(Map<String, dynamic> item) {
    final id = item['id'];
    final snippet = item['snippet'];
    final contentDetails = item['contentDetails'];
    final statistics = item['statistics'];
    final status = item['status'];
    if (id is! String ||
        snippet is! Map<String, dynamic> ||
        contentDetails is! Map<String, dynamic> ||
        statistics is! Map<String, dynamic> ||
        status is! Map<String, dynamic> ||
        status['embeddable'] == false) {
      return null;
    }

    final title = snippet['title'];
    final description = snippet['description'];
    final channelTitle = snippet['channelTitle'];
    final thumbnails = snippet['thumbnails'];
    final tags = snippet['tags'];
    final duration = contentDetails['duration'];
    final viewCount = statistics['viewCount'];

    if (title is! String ||
        description is! String ||
        channelTitle is! String ||
        thumbnails is! Map<String, dynamic> ||
        duration is! String) {
      return null;
    }

    final thumbnail =
        thumbnails['high'] ?? thumbnails['medium'] ?? thumbnails['default'];
    if (thumbnail is! Map<String, dynamic> || thumbnail['url'] is! String) {
      return null;
    }

    final durationSeconds = _durationInSeconds(duration);
    if (durationSeconds == null || durationSeconds > 180) return null;

    final tagList = tags is List ? tags.whereType<String>() : const <String>[];
    final hasShortMarker = tagList.any(
          (tag) => tag.toLowerCase().contains('shorts'),
        ) ||
        RegExp(r'#shorts\b', caseSensitive: false)
            .hasMatch('$title $description');
    if (!hasShortMarker) return null;

    return YouTubeShort(
      id: id,
      title: title,
      description: description,
      channelTitle: channelTitle,
      thumbnailUrl: thumbnail['url'] as String,
      viewCount: viewCount is String ? int.tryParse(viewCount) : null,
    );
  }

  int? _durationInSeconds(String duration) {
    final match = RegExp(
      r'^PT(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?$',
    ).firstMatch(duration);
    if (match == null) return null;

    final hours = int.tryParse(match[1] ?? '0') ?? 0;
    final minutes = int.tryParse(match[2] ?? '0') ?? 0;
    final seconds = int.tryParse(match[3] ?? '0') ?? 0;
    return hours * 3600 + minutes * 60 + seconds;
  }
}
