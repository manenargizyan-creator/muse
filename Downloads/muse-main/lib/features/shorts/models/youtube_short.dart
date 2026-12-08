class YouTubeShort {
  const YouTubeShort({
    required this.id,
    required this.title,
    required this.description,
    required this.channelTitle,
    required this.thumbnailUrl,
    required this.viewCount,
  });

  final String id;
  final String title;
  final String description;
  final String channelTitle;
  final String thumbnailUrl;
  final int? viewCount;
}
