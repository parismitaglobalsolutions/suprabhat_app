import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/api_image.dart';
import '../utils/constants.dart';

class ApiService {
  static const _baseUrl = 'https://api.pexels.com/v1';
  static final _client = http.Client();

  static bool get isConfigured => ApiConfig.pexelsApiKey.isNotEmpty;

  static Future<List<ApiImage>> searchImages(String query,
      {int page = 1}) async {
    if (!isConfigured) {
      throw Exception(
        'Pexels API key not set.\n'
        'Copy secrets.example.json to secrets.json, add your free key from\n'
        'https://www.pexels.com/api/, then run with\n'
        '--dart-define-from-file=secrets.json',
      );
    }

    final uri = Uri.parse('$_baseUrl/search').replace(queryParameters: {
      'query': query,
      'per_page': '20',
      'page': page.toString(),
      'orientation': 'square',
    });

    final response = await _client.get(uri, headers: {
      'Authorization': ApiConfig.pexelsApiKey,
    }).timeout(const Duration(seconds: 12));

    if (response.statusCode == 200) {
      final data = json.decode(response.body) as Map<String, dynamic>;
      final photos = data['photos'] as List<dynamic>;
      return photos
          .map((p) => ApiImage.fromPexels(p as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Search failed (${response.statusCode})');
    }
  }

  static Future<List<ApiImage>> getMorningImages() =>
      searchImages('good morning sunrise nature flowers');
}
