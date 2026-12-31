import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import 'app_config.dart';

class BackendApiException implements Exception {
  const BackendApiException(this.message, {this.statusCode, this.code});

  final String message;
  final int? statusCode;
  final String? code;

  @override
  String toString() => message;
}

class BackendApiService {
  BackendApiService({
    FirebaseAuth? auth,
    http.Client? client,
    String? baseUrl,
    Future<String?> Function()? tokenProvider,
  }) : _auth = auth,
       _client = client ?? http.Client(),
       _baseUrl = baseUrl ?? AppConfig.apiBaseUrl,
       _tokenProvider = tokenProvider;

  static const _timeout = Duration(seconds: 12);

  final FirebaseAuth? _auth;
  final http.Client _client;
  final String _baseUrl;
  final Future<String?> Function()? _tokenProvider;

  Future<Map<String, dynamic>> getProfile() async {
    final response = await _send('GET', 'profile');
    final profile = response['profile'];
    if (profile is! Map) {
      throw const BackendApiException(
        'The server returned an invalid profile.',
      );
    }
    return Map<String, dynamic>.from(profile);
  }

  Future<Map<String, dynamic>> saveProfile({
    required String name,
    String city = '',
  }) async {
    final response = await _send(
      'PUT',
      'profile',
      body: {'name': name.trim(), 'city': city.trim()},
    );
    final profile = response['profile'];
    if (profile is! Map) {
      throw const BackendApiException(
        'The server returned an invalid profile.',
      );
    }
    return Map<String, dynamic>.from(profile);
  }

  Future<List<Map<String, dynamic>>> getFavorites() async {
    final response = await _send('GET', 'favorites');
    final favorites = response['favorites'];
    if (favorites is! List) {
      throw const BackendApiException('The server returned invalid favorites.');
    }
    return favorites
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Future<void> saveFavorite(Map<String, dynamic> product) async {
    await _send('POST', 'favorites', body: product);
  }

  Future<void> removeFavorite(String barcode) async {
    await _send('DELETE', 'favorites/${Uri.encodeComponent(barcode)}');
  }

  Future<void> recordScan(Map<String, dynamic> scan) async {
    await _send('POST', 'history', body: scan);
  }

  Future<List<Map<String, dynamic>>> getHistory() async {
    final response = await _send('GET', 'history');
    final scans = response['scans'];
    if (scans is! List) {
      throw const BackendApiException(
        'The server returned invalid scan history.',
      );
    }
    return scans
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Future<void> clearHistory() async {
    await _send('DELETE', 'history');
  }

  Future<int> syncGuestHistory(List<Map<String, dynamic>> items) async {
    if (items.isEmpty) return 0;
    final response = await _send(
      'POST',
      'history/sync',
      body: {'items': items},
    );
    final count = response['synced'];
    if (count is! int) {
      throw const BackendApiException(
        'The server returned an invalid sync result.',
      );
    }
    return count;
  }

  Future<void> sendFeedback({
    required String message,
    String barcode = '',
  }) async {
    await _send(
      'POST',
      'feedback',
      body: {'message': message.trim(), 'barcode': barcode},
    );
  }

  Future<void> submitProduct(Map<String, dynamic> submission) async {
    await _send('POST', 'submissions', body: submission);
  }

  Future<void> deleteAccount() async {
    await _send('DELETE', 'account');
    await (_auth ?? FirebaseAuth.instance).signOut();
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final user = _tokenProvider == null
        ? (_auth ?? FirebaseAuth.instance).currentUser
        : null;
    if (_tokenProvider == null && user == null) {
      throw const BackendApiException(
        'Sign in is required for this action.',
        statusCode: 401,
        code: 'unauthorized',
      );
    }

    final token = _tokenProvider == null
        ? await user!.getIdToken()
        : await _tokenProvider();
    if (token == null || token.isEmpty) {
      throw const BackendApiException('Could not get a fresh sign-in token.');
    }

    final request = http.Request(method, Uri.parse('$_baseUrl/$path'))
      ..headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
        if (body != null) 'Content-Type': 'application/json',
      });
    if (body != null) request.body = jsonEncode(body);

    try {
      final streamed = await _client.send(request).timeout(_timeout);
      final response = await http.Response.fromStream(
        streamed,
      ).timeout(_timeout);
      if (response.statusCode == 204 || response.body.isEmpty) {
        if (response.statusCode >= 200 && response.statusCode < 300) return {};
      }

      Map<String, dynamic> decoded = {};
      try {
        final value = jsonDecode(response.body);
        if (value is Map<String, dynamic>) decoded = value;
      } on FormatException {
        throw BackendApiException(
          'The server returned an unreadable response (HTTP ${response.statusCode}).',
          statusCode: response.statusCode,
        );
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw BackendApiException(
          decoded['message']?.toString() ??
              'The server could not complete the request.',
          statusCode: response.statusCode,
          code: decoded['error']?.toString(),
        );
      }
      return decoded;
    } on TimeoutException {
      throw const BackendApiException(
        'The server did not respond in time. Check your connection and retry.',
      );
    } on SocketException {
      throw const BackendApiException(
        'Could not reach the server. Check your connection and retry.',
      );
    } on http.ClientException {
      throw const BackendApiException(
        'Could not reach the server. Check your connection and retry.',
      );
    }
  }
}
