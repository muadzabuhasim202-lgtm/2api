import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class UnsplashService {
  static const String _baseUrl = 'https://api.unsplash.com/search/photos';

  Future<List<String>> searchPhotos(String query) async {
    if (!ApiConfig.hasUnsplashKey) return [];

    try {
      final uri = Uri.parse(
        '$_baseUrl?query=${Uri.encodeComponent(query)}'
        '&client_id=${ApiConfig.unsplashAccessKey}'
        '&per_page=5',
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List? ?? [];
        return results
            .map<String>((r) => r['urls']['regular'] as String)
            .toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}
