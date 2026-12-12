import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

/// What Wikipedia says about a place.
class WikiSummary {
  const WikiSummary({required this.title, required this.extract, required this.pageUrl, this.imageUrl});

  final String title;

  /// The first paragraph of the article.
  final String extract;

  /// Link to the full article.
  final String pageUrl;

  final String? imageUrl;

  /// Builds it from the Wikipedia REST API answer (Flutter Advanced - Session 4: JSON).
  factory WikiSummary.fromJson(Map<String, dynamic> json) => WikiSummary(
        title: json['title'] as String,
        extract: (json['extract'] as String?) ?? '',
        pageUrl: ((json['content_urls'] as Map?)?['mobile'] as Map?)?['page'] as String? ??
            'https://en.wikipedia.org/wiki/${Uri.encodeComponent(json['title'] as String)}',
        imageUrl: (json['thumbnail'] as Map?)?['source'] as String?,
      );
}

/// Gets extra information about a place from Wikipedia.
abstract class WikiRepository {
  /// Null when Wikipedia has no article for [placeName].
  Future<WikiSummary?> getSummary(String placeName);
}

/// Wikipedia API with Dio (Flutter Advanced - Session 4: Dio). Free, no key, no account.
///
/// 1. GET /api/rest_v1/page/summary/{title}  -> the article's first paragraph and photo
/// 2. If there is no article with that exact name, GET /w/api.php?action=opensearch
///    finds the closest title, then step 1 runs again with it.
class DioWikiRepository implements WikiRepository {
  DioWikiRepository({Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: 'https://en.wikipedia.org/',
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
              // Wikipedia asks apps to say who they are (browsers don't allow this header).
              headers: kIsWeb ? null : {'User-Agent': 'TourGuideApp/1.0 (Flutter student project)'},
            ));

  final Dio _dio;

  /// Answers already fetched, so opening a place again doesn't call the API again.
  final Map<String, WikiSummary?> _memory = {};

  @override
  Future<WikiSummary?> getSummary(String placeName) async {
    if (_memory.containsKey(placeName)) return _memory[placeName];

    var summary = await _summary(placeName);
    if (summary == null) {
      final title = await _search(placeName);
      if (title != null) summary = await _summary(title);
    }
    _memory[placeName] = summary;
    return summary;
  }

  Future<WikiSummary?> _summary(String title) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'api/rest_v1/page/summary/${Uri.encodeComponent(title.replaceAll(' ', '_'))}',
      );
      final json = response.data;
      // Skip "may refer to" pages and empty answers.
      if (json == null || json['type'] == 'disambiguation') return null;
      final summary = WikiSummary.fromJson(json);
      return summary.extract.isEmpty ? null : summary;
    } on DioException {
      return null;
    }
  }

  Future<String?> _search(String text) async {
    try {
      final response = await _dio.get<List<dynamic>>('w/api.php', queryParameters: {
        'action': 'opensearch',
        'search': text,
        'limit': 1,
        'namespace': 0,
        'format': 'json',
        'origin': '*',
      });
      final titles = response.data != null && response.data!.length > 1 ? response.data![1] as List : const [];
      return titles.isEmpty ? null : titles.first as String;
    } on DioException {
      return null;
    }
  }
}
