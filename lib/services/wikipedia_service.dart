import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/place_data.dart';

class WikipediaService {
  static const String _baseUrl =
      'https://en.wikipedia.org/api/rest_v1/page/summary/';

  Future<PlaceData?> fetchSummary(String query) async {
    try {
      final uri = Uri.parse('$_baseUrl${Uri.encodeComponent(query)}');
      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final extract = data['extract'] as String? ?? '';
        final truncated = extract.length > 500
            ? '${extract.substring(0, 497)}...'
            : extract;

        return PlaceData(
          query: query,
          title: data['title'] ?? query,
          description: truncated,
          thumbnailUrl: data['thumbnail']?['source'],
          wikipediaUrl: data['content_urls']?['desktop']?['page'],
        );
      } else if (response.statusCode == 404) {
        return PlaceData(
          query: query,
          title: _capitalize(query),
          description: 'No Wikipedia entry found for "$query".',
        );
      }
      return null;
    } catch (e) {
      return PlaceData(
        query: query,
        title: _capitalize(query),
        description: 'Unable to fetch Wikipedia data. Check your connection.',
      );
    }
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }
}

class WikipediaResult {
  final String title;
  final String extract;
  final String? thumbnailUrl;
  final String? pageUrl;

  WikipediaResult({
    required this.title,
    required this.extract,
    this.thumbnailUrl,
    this.pageUrl,
  });
}
