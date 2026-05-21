class PlaceData {
  final String query;
  final String title;
  final String description;
  final String? thumbnailUrl;
  final String? wikipediaUrl;
  final List<String> imageUrls;

  PlaceData({
    required this.query,
    required this.title,
    required this.description,
    this.thumbnailUrl,
    this.wikipediaUrl,
    this.imageUrls = const [],
  });

  bool get hasUnsplashImages => imageUrls.isNotEmpty;

  bool get hasWikipediaData =>
      thumbnailUrl != null || description.isNotEmpty;
}
