import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'app_config.dart';

class OpenFoodFactsSearchException implements Exception {
  const OpenFoodFactsSearchException(
    this.message, {
    this.statusCode,
    this.retryAfter,
  });

  final String message;
  final int? statusCode;
  final Duration? retryAfter;

  @override
  String toString() => message;
}

class OpenFoodFactsProduct {
  const OpenFoodFactsProduct({
    required this.barcode,
    required this.name,
    required this.brand,
    required this.quantity,
    required this.imageUrl,
    required this.nutriScore,
  });

  final String barcode;
  final String name;
  final String brand;
  final String quantity;
  final String imageUrl;
  final String nutriScore;

  factory OpenFoodFactsProduct.fromJson(Map<String, dynamic> json) =>
      OpenFoodFactsProduct(
        barcode: json['code']?.toString() ?? '',
        name: json['product_name']?.toString() ?? '',
        brand: json['brands']?.toString() ?? '',
        quantity: json['quantity']?.toString() ?? '',
        imageUrl:
            json['image_front_small_url']?.toString() ??
            json['image_front_url']?.toString() ??
            '',
        nutriScore: json['nutriscore_grade']?.toString() ?? '',
      );
}

class OpenFoodFactsSearchService {
  OpenFoodFactsSearchService({
    http.Client? client,
    String? contactEmail,
    Duration timeout = const Duration(seconds: 15),
  }) : _client = client ?? http.Client(),
       _contactEmail = contactEmail,
       _timeout = timeout;

  final http.Client _client;
  final String? _contactEmail;
  final Duration _timeout;

  String get userAgent {
    final email = (_contactEmail ?? AppConfig.openFoodFactsContactEmail).trim();
    return email.isEmpty
        ? 'HalalScans/1.0'
        : 'HalalScans/1.0 (contact: $email)';
  }

  Future<List<OpenFoodFactsProduct>> search({
    required String query,
    required int page,
    required int pageSize,
  }) async {
    final normalizedQuery = query.trim();
    if (normalizedQuery.isEmpty) return const [];
    final uri = Uri.https('world.openfoodfacts.org', '/cgi/search.pl', {
      'search_terms': normalizedQuery,
      'json': '1',
      'page': '$page',
      'page_size': '$pageSize',
      'fields':
          'code,product_name,brands,quantity,image_front_small_url,image_front_url,nutriscore_grade',
    });

    try {
      final response = await _client
          .get(uri, headers: {'User-Agent': userAgent})
          .timeout(_timeout);
      if (response.statusCode == 429) {
        final seconds = int.tryParse(response.headers['retry-after'] ?? '');
        throw OpenFoodFactsSearchException(
          seconds == null
              ? 'Open Food Facts is rate limiting searches. Wait a moment and retry.'
              : 'Open Food Facts is rate limiting searches. Retry in $seconds seconds.',
          statusCode: 429,
          retryAfter: seconds == null ? null : Duration(seconds: seconds),
        );
      }
      if (response.statusCode != 200) {
        throw OpenFoodFactsSearchException(
          'Open Food Facts search failed with HTTP ${response.statusCode}.',
          statusCode: response.statusCode,
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic> || decoded['products'] is! List) {
        throw const OpenFoodFactsSearchException(
          'Open Food Facts returned an invalid search response.',
        );
      }
      return (decoded['products'] as List)
          .whereType<Map>()
          .map(
            (product) => OpenFoodFactsProduct.fromJson(
              Map<String, dynamic>.from(product),
            ),
          )
          .where(
            (product) => product.name.isNotEmpty || product.barcode.isNotEmpty,
          )
          .toList();
    } on TimeoutException {
      throw const OpenFoodFactsSearchException(
        'Search timed out. Check your connection and try again.',
      );
    } on SocketException {
      throw const OpenFoodFactsSearchException(
        'Could not reach Open Food Facts. Check your connection and retry.',
      );
    } on http.ClientException {
      throw const OpenFoodFactsSearchException(
        'Could not reach Open Food Facts. Check your connection and retry.',
      );
    } on FormatException {
      throw const OpenFoodFactsSearchException(
        'Open Food Facts returned invalid search data.',
      );
    }
  }
}
