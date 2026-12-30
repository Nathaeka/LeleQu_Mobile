import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'token_storage.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;

  const ApiException({
    required this.statusCode,
    required this.message,
  });

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiClient {
  ApiClient._({http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client();

  static final ApiClient instance = ApiClient._();

  final http.Client _httpClient;

  Uri _buildUri(String path, [Map<String, String>? queryParameters]) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final base = Uri.parse(ApiConfig.baseUrl);
    final filteredQuery = queryParameters == null
        ? null
        : Map<String, String>.fromEntries(
            queryParameters.entries.where((e) => e.value.isNotEmpty),
          );

    return base.replace(
      path: '${base.path}$normalizedPath',
      queryParameters:
          filteredQuery != null && filteredQuery.isNotEmpty ? filteredQuery : null,
    );
  }

  Future<Map<String, String>> _buildHeaders({required bool auth}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (auth) {
      final token = await TokenStorage.instance.getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  dynamic _handleResponse(http.Response response) {
    final rawBody = response.body.trim();
    dynamic decoded;
    if (rawBody.isNotEmpty) {
      decoded = jsonDecode(rawBody);
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    String message = 'Permintaan gagal (HTTP ${response.statusCode}).';
    if (decoded is Map<String, dynamic> && decoded['message'] != null) {
      final rawMessage = decoded['message'];
      if (rawMessage is List) {
        message = rawMessage.join(', ');
      } else {
        message = rawMessage.toString();
      }
    }

    throw ApiException(statusCode: response.statusCode, message: message);
  }

  Future<dynamic> get(
    String path, {
    Map<String, String>? queryParameters,
    bool auth = true,
  }) async {
    final uri = _buildUri(path, queryParameters);
    final headers = await _buildHeaders(auth: auth);
    final response = await _httpClient.get(uri, headers: headers);
    return _handleResponse(response);
  }

  Future<Uint8List> getBytes(
    String path, {
    Map<String, String>? queryParameters,
    bool auth = true,
  }) async {
    final uri = _buildUri(path, queryParameters);
    final headers = await _buildHeaders(auth: auth);
    headers['Accept'] = '*/*';
    final response = await _httpClient.get(uri, headers: headers);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response.bodyBytes;
    }
    _handleResponse(response);
    throw ApiException(
      statusCode: response.statusCode,
      message: 'Gagal mengunduh file (HTTP ${response.statusCode}).',
    );
  }

  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    bool auth = true,
  }) async {
    final uri = _buildUri(path);
    final headers = await _buildHeaders(auth: auth);
    final response = await _httpClient.post(
      uri,
      headers: headers,
      body: body != null ? jsonEncode(body) : null,
    );
    return _handleResponse(response);
  }

  Future<dynamic> patch(
    String path, {
    Map<String, dynamic>? body,
    bool auth = true,
  }) async {
    final uri = _buildUri(path);
    final headers = await _buildHeaders(auth: auth);
    final response = await _httpClient.patch(
      uri,
      headers: headers,
      body: body != null ? jsonEncode(body) : null,
    );
    return _handleResponse(response);
  }

  Future<dynamic> delete(
    String path, {
    bool auth = true,
  }) async {
    final uri = _buildUri(path);
    final headers = await _buildHeaders(auth: auth);
    final response = await _httpClient.delete(uri, headers: headers);
    return _handleResponse(response);
  }
}
