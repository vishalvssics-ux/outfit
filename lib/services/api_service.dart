import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:flutter_outfit/config/api_config.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiService {
  static String? _authToken;

  static String? get authToken => _authToken;

  static void setToken(String? token) {
    _authToken = token;
  }

  static Map<String, String> _headers({bool requiresAuth = true}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (requiresAuth && _authToken != null && _authToken!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    return headers;
  }

  static Uri _buildUri(String endpoint, [Map<String, String>? queryParams]) {
    final normalized = endpoint.startsWith('/') ? endpoint : '/$endpoint';
    final uri = Uri.parse('${ApiConfig.baseUrl}$normalized');
    if (queryParams != null && queryParams.isNotEmpty) {
      return uri.replace(queryParameters: queryParams);
    }
    return uri;
  }

  static Map<String, dynamic> _handleResponse(http.Response response) {
    Map<String, dynamic> decoded = {};
    if (response.body.isNotEmpty) {
      try {
        final raw = jsonDecode(response.body);
        if (raw is Map<String, dynamic>) {
          decoded = raw;
        }
      } catch (_) {
        decoded = {'message': response.body};
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    final message = decoded['message']?.toString() ??
        'Request failed with status ${response.statusCode}';
    throw ApiException(message, statusCode: response.statusCode);
  }

  static Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() requestFn,
  ) async {
    try {
      final response = await requestFn().timeout(const Duration(seconds: 20));
      return _handleResponse(response);
    } on SocketException {
      throw ApiException(
        'Cannot connect to server. Make sure flutteroutfitbackend is running.',
      );
    } on TimeoutException {
      throw ApiException('Connection timed out. Please try again.');
    } on http.ClientException {
      throw ApiException(
        'Network error. Check that the backend server is reachable.',
      );
    }
  }

  static Future<Map<String, dynamic>> get(
    String endpoint, {
    Map<String, String>? queryParams,
    bool requiresAuth = true,
  }) {
    return _send(
      () => http.get(
        _buildUri(endpoint, queryParams),
        headers: _headers(requiresAuth: requiresAuth),
      ),
    );
  }

  static Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) {
    return _send(
      () => http.post(
        _buildUri(endpoint),
        headers: _headers(requiresAuth: requiresAuth),
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  static Future<Map<String, dynamic>> put(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) {
    return _send(
      () => http.put(
        _buildUri(endpoint),
        headers: _headers(requiresAuth: requiresAuth),
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  static Future<Map<String, dynamic>> patch(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) {
    return _send(
      () => http.patch(
        _buildUri(endpoint),
        headers: _headers(requiresAuth: requiresAuth),
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  static Future<Map<String, dynamic>> delete(
    String endpoint, {
    bool requiresAuth = true,
  }) {
    return _send(
      () => http.delete(
        _buildUri(endpoint),
        headers: _headers(requiresAuth: requiresAuth),
      ),
    );
  }

  static Future<Map<String, dynamic>> sendMultipart(
    String method,
    String endpoint, {
    required Map<String, String> fields,
    String? fileField,
    String? filePath,
    bool requiresAuth = true,
  }) async {
    try {
      final request = http.MultipartRequest(method, _buildUri(endpoint));
      request.headers['Accept'] = 'application/json';
      if (requiresAuth && _authToken != null && _authToken!.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $_authToken';
      }

      request.fields.addAll(fields);

      if (fileField != null && filePath != null && filePath.isNotEmpty) {
        final lower = filePath.toLowerCase();
        String subtype = 'jpeg';
        if (lower.endsWith('.png')) {
          subtype = 'png';
        } else if (lower.endsWith('.webp')) {
          subtype = 'webp';
        } else if (lower.endsWith('.gif')) {
          subtype = 'gif';
        }
        request.files.add(
          await http.MultipartFile.fromPath(
            fileField,
            filePath,
            contentType: MediaType('image', subtype),
          ),
        );
      }

      final streamed = await request.send().timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamed);
      return _handleResponse(response);
    } on SocketException {
      throw ApiException(
        'Cannot connect to server. Make sure flutteroutfitbackend is running.',
      );
    } on TimeoutException {
      throw ApiException('Upload timed out. Please try again.');
    } on http.ClientException {
      throw ApiException(
        'Network error. Check that the backend server is reachable.',
      );
    }
  }
}
