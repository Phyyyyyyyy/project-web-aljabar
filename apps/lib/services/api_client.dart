import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient._();

  static const String _configuredAuthBaseUrl = String.fromEnvironment(
    'AUTH_BASE_URL',
  );
  static const String _configuredProfileBaseUrl = String.fromEnvironment(
    'PROFILE_BASE_URL',
  );
  static const String _configuredSubscriptionBaseUrl = String.fromEnvironment(
    'SUBSCRIPTION_BASE_URL',
  );

  static String get _apiHost {
    final host = Uri.base.host;
    return host.isEmpty ? '127.0.0.1' : host;
  }

  static String _resolveBaseUrl(
    String configured,
    int localPort, {
    String fallbackConfigured = '',
  }) {
    for (final candidate in [configured, fallbackConfigured]) {
      final trimmed = candidate.trim();
      if (trimmed.isNotEmpty) {
        return trimmed.endsWith('/')
            ? trimmed.substring(0, trimmed.length - 1)
            : trimmed;
      }
    }
    return 'http://$_apiHost:$localPort';
  }

  static String get authBaseUrl =>
      _resolveBaseUrl(_configuredAuthBaseUrl, 8001);
  static String get profileBaseUrl => _resolveBaseUrl(
    _configuredProfileBaseUrl,
    8002,
    fallbackConfigured: _configuredAuthBaseUrl,
  );
  static String get subscriptionBaseUrl => _resolveBaseUrl(
    _configuredSubscriptionBaseUrl,
    8003,
    fallbackConfigured: _configuredAuthBaseUrl,
  );

  static final http.Client _client = http.Client();

  static Future<Map<String, dynamic>> get(String url, {String? token}) {
    return _send(_client.get(Uri.parse(url), headers: _headers(token)));
  }

  static Future<Map<String, dynamic>> post(
    String url,
    Map<String, dynamic> body, {
    String? token,
  }) {
    return _send(
      _client.post(
        Uri.parse(url),
        headers: _headers(token),
        body: jsonEncode(body),
      ),
    );
  }

  static Future<Map<String, dynamic>> patch(
    String url,
    Map<String, dynamic> body, {
    String? token,
  }) {
    return _send(
      _client.patch(
        Uri.parse(url),
        headers: _headers(token),
        body: jsonEncode(body),
      ),
    );
  }

  static Map<String, String> _headers(String? token) {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<Map<String, dynamic>> _send(
    Future<http.Response> request,
  ) async {
    late final http.Response response;
    try {
      response = await request.timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const ApiException('Server terlalu lama merespons.');
    } on http.ClientException {
      throw const ApiException(
        'Tidak dapat terhubung ke server. Pastikan Docker Compose berjalan.',
      );
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const ApiException('Server mengirim respons yang tidak valid.');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const ApiException('Format respons server tidak dikenali.');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final detail = decoded['detail'];
      final message = detail is String
          ? detail
          : 'Permintaan gagal (${response.statusCode}).';
      throw ApiException(message);
    }

    return decoded;
  }
}
