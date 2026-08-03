import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String? _token;

  void setToken(String? token) {
    _token = token;
  }

  Map<String, String> get _headers {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Future<Map<String, dynamic>> get(String endpoint, {Map<String, String>? queryParams}) async {
    final uri = Uri.parse('${AppConstants.baseUrl}$endpoint').replace(queryParameters: queryParams);
    debugPrint('[API] GET  $uri');
    try {
      final response = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 30));
      return _handleResponse(response, endpoint);
    } catch (e, stack) {
      return _handleError(e, stack, endpoint, uri.toString());
    }
  }

  Future<Map<String, dynamic>> post(String endpoint, {Map<String, dynamic>? body}) async {
    final uri = Uri.parse('${AppConstants.baseUrl}$endpoint');
    debugPrint('[API] POST $uri');
    if (body != null) debugPrint('[API] BODY ${jsonEncode(body)}');
    try {
      final response = await http
          .post(uri, headers: _headers, body: body != null ? jsonEncode(body) : null)
          .timeout(const Duration(seconds: 30));
      return _handleResponse(response, endpoint);
    } catch (e, stack) {
      return _handleError(e, stack, endpoint, uri.toString());
    }
  }

  Future<Map<String, dynamic>> put(String endpoint, {Map<String, dynamic>? body}) async {
    final uri = Uri.parse('${AppConstants.baseUrl}$endpoint');
    debugPrint('[API] PUT  $uri');
    if (body != null) debugPrint('[API] BODY ${jsonEncode(body)}');
    try {
      final response = await http
          .put(uri, headers: _headers, body: body != null ? jsonEncode(body) : null)
          .timeout(const Duration(seconds: 30));
      return _handleResponse(response, endpoint);
    } catch (e, stack) {
      return _handleError(e, stack, endpoint, uri.toString());
    }
  }

  Future<Map<String, dynamic>> delete(String endpoint, {Map<String, dynamic>? body}) async {
    final uri = Uri.parse('${AppConstants.baseUrl}$endpoint');
    debugPrint('[API] DELETE $uri');
    try {
      final response = await http
          .delete(uri, headers: _headers, body: body != null ? jsonEncode(body) : null)
          .timeout(const Duration(seconds: 30));
      return _handleResponse(response, endpoint);
    } catch (e, stack) {
      return _handleError(e, stack, endpoint, uri.toString());
    }
  }

  Map<String, dynamic> _handleResponse(http.Response response, String endpoint) {
    debugPrint('[API] RESP ${response.statusCode} $endpoint');
    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        debugPrint('[API] OK   $endpoint => ${_truncate(response.body)}');
        return data;
      } catch (e) {
        throw ApiException(statusCode: response.statusCode, message: 'Invalid JSON response: $e');
      }
    }

    String raw = response.body;
    debugPrint('[API] ERR  ${response.statusCode} $endpoint => ${_truncate(raw)}');
    final message = _extractErrorMessage(raw);
    throw ApiException(statusCode: response.statusCode, message: message, raw: raw);
  }

  Never _handleError(Object e, StackTrace stack, String endpoint, String url) {
    String message;
    if (e is SocketException) {
      message = 'Network error (no internet / host unreachable): $url';
    } else if (e is HttpException) {
      message = 'HTTP error: $e';
    } else     if (e is ApiException) {
      throw e;
    } else {
      message = 'Request failed ($endpoint): $e';
    }
    debugPrint('[API] EXCEPTION $endpoint => $message');
    debugPrint('$stack');
    throw ApiException(statusCode: 0, message: message);
  }

  String _extractErrorMessage(String raw) {
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      if (data['message'] is String && (data['message'] as String).isNotEmpty) {
        return data['message'] as String;
      }
      if (data['error'] is String && (data['error'] as String).isNotEmpty) {
        return data['error'] as String;
      }
      final errors = data['errors'];
      if (errors is Map) {
        for (final value in errors.values) {
          if (value is String && value.isNotEmpty) return value;
          if (value is List && value.isNotEmpty) return value.first.toString();
        }
      }
    } catch (_) {
      if (raw.isNotEmpty) return raw;
    }
    return 'Something went wrong';
  }

  String _truncate(String value, [int max = 500]) {
    return value.length > max ? '${value.substring(0, max)}...' : value;
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String message;
  final String? raw;

  ApiException({required this.statusCode, required this.message, this.raw});

  @override
  String toString() => '[API $statusCode] $message';
}
