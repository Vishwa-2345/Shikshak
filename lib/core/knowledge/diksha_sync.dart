import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DikshaEndpoint {
  final String baseUrl;
  final String? apiKey;
  final Duration timeout;

  const DikshaEndpoint({
    this.baseUrl = 'https://dev.diksha.gov.in/api',
    this.apiKey,
    this.timeout = const Duration(seconds: 10),
  });
}

class DikshaSyncService {
  final DikshaEndpoint _endpoint;
  bool _isOnline = false;

  DikshaSyncService({DikshaEndpoint? endpoint})
    : _endpoint = endpoint ?? const DikshaEndpoint();

  bool get isOnline => _isOnline;

  String? get frameworkReadUrl => '${_endpoint.baseUrl}/framework/v1/read';

  String? get dialCodeReadUrl => '${_endpoint.baseUrl}/dial/v1/read';

  String? get contentSearchUrl => _endpoint.apiKey != null
      ? '${_endpoint.baseUrl}/content/v1/search'
      : null;

  Map<String, String> get _headers {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (_endpoint.apiKey != null) {
      headers['Authorization'] = 'Bearer ${_endpoint.apiKey}';
    }
    return headers;
  }

  Future<Map<String, dynamic>> fetchFramework(String frameworkId) async {
    final url = '$frameworkReadUrl/$frameworkId';
    final response = await _makeRequest(url);
    return response;
  }

  Future<Map<String, dynamic>> resolveDialCode(String dialCode) async {
    final url = '$dialCodeReadUrl/$dialCode';
    final response = await _makeRequest(url);
    return response;
  }

  Future<List<Map<String, dynamic>>> searchContent({
    required String query,
    String? subject,
    String? grade,
    String? medium,
    int limit = 10,
  }) async {
    if (contentSearchUrl == null) {
      throw DikshaApiException('Content Search API requires an API key');
    }
    final body = {
      'request': {
        'query': query,
        'filters': {
          if (subject != null) 'subject': [subject],
          if (grade != null) 'gradeLevel': [grade],
          if (medium != null) 'medium': [medium],
        },
        'limit': limit,
      },
    };
    final response = await _makePostRequest(contentSearchUrl!, body);
    final results = response['result']?['content'] as List<dynamic>? ?? [];
    return results.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> fetchCompetencyMap({
    required String frameworkId,
    String? subject,
    String? grade,
  }) async {
    final framework = await fetchFramework(frameworkId);
    final categories =
        framework['result']?['framework']?['categories'] as List<dynamic>? ??
        [];
    return _extractCompetencies(categories, subject: subject, grade: grade);
  }

  List<Map<String, dynamic>> _extractCompetencies(
    List<dynamic> categories, {
    String? subject,
    String? grade,
  }) {
    final competencies = <Map<String, dynamic>>[];
    for (final category in categories) {
      final terms = category['terms'] as List<dynamic>? ?? [];
      for (final term in terms) {
        final termSubject = term['subject'] as String?;
        final termGrade = term['gradeLevel'] as String?;
        if (subject != null && termSubject != subject) continue;
        if (grade != null && termGrade != grade) continue;
        competencies.add({
          'id': term['identifier'] ?? '',
          'code': term['code'] ?? '',
          'name': term['name'] ?? '',
          'description': term['description'] ?? '',
          'subject': termSubject,
          'gradeLevel': termGrade,
          'associations': term['associations'] ?? [],
        });
      }
    }
    return competencies;
  }

  Future<Map<String, dynamic>> _makeRequest(String url) async {
    try {
      _isOnline = true;
      final response = await _httpGet(url);
      if (response['responseCode'] != null &&
          response['responseCode'] != 'OK') {
        throw DikshaApiException(
          'DIKSHA API error: ${response['responseCode']}',
        );
      }
      return response;
    } catch (e) {
      _isOnline = false;
      throw DikshaApiException('DIKSHA API request failed: $e');
    }
  }

  Future<Map<String, dynamic>> _makePostRequest(
    String url,
    Map<String, dynamic> body,
  ) async {
    try {
      _isOnline = true;
      final response = await _httpPost(url, body);
      return response;
    } catch (e) {
      _isOnline = false;
      throw DikshaApiException('DIKSHA API post request failed: $e');
    }
  }

  Future<Map<String, dynamic>> _httpGet(String url) async {
    final uri = Uri.parse(url);
    final client = _createHttpClient();
    try {
      final response = await client
          .get(uri, headers: _headers)
          .timeout(_endpoint.timeout);
      return jsonDecode(response.body) as Map<String, dynamic>;
    } finally {
      client.close();
    }
  }

  Future<Map<String, dynamic>> _httpPost(
    String url,
    Map<String, dynamic> body,
  ) async {
    final uri = Uri.parse(url);
    final client = _createHttpClient();
    try {
      final response = await client
          .post(uri, headers: _headers, body: jsonEncode(body))
          .timeout(_endpoint.timeout);
      return jsonDecode(response.body) as Map<String, dynamic>;
    } finally {
      client.close();
    }
  }

  dynamic _createHttpClient() {
    try {
      return _httpPackage();
    } catch (_) {
      return _httpPackage();
    }
  }

  dynamic _httpPackage() {
    throw UnimplementedError(
      'HTTP client not available. Use a platform-specific implementation.',
    );
  }
}

class DikshaApiException implements Exception {
  final String message;
  const DikshaApiException(this.message);

  @override
  String toString() => 'DikshaApiException: $message';
}

final dikshaSyncServiceProvider = Provider<DikshaSyncService>((ref) {
  return DikshaSyncService();
});
