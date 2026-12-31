import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'app_config.dart';

enum ProductLookupOutcome { found, notFound, incomplete, failure }

class ProductLookupResult {
  final ProductLookupOutcome outcome;
  final Map<String, dynamic>? product;
  final String? errorMessage;
  final int? statusCode;

  const ProductLookupResult._({
    required this.outcome,
    this.product,
    this.errorMessage,
    this.statusCode,
  });

  const ProductLookupResult.found(Map<String, dynamic> product)
    : this._(outcome: ProductLookupOutcome.found, product: product);

  const ProductLookupResult.notFound()
    : this._(outcome: ProductLookupOutcome.notFound);

  const ProductLookupResult.incomplete(Map<String, dynamic> product)
    : this._(outcome: ProductLookupOutcome.incomplete, product: product);

  const ProductLookupResult.failure(String message, {int? statusCode})
    : this._(
        outcome: ProductLookupOutcome.failure,
        errorMessage: message,
        statusCode: statusCode,
      );
}

class ProductLookupService {
  static const _requestTimeout = Duration(seconds: 10);
  final http.Client? _client;
  final String? _contactEmail;

  ProductLookupService({http.Client? client, String? contactEmail})
    : _client = client,
      _contactEmail = contactEmail;

  String get userAgent {
    final email = (_contactEmail ?? AppConfig.openFoodFactsContactEmail).trim();
    return email.isEmpty
        ? 'HalalScans/1.0'
        : 'HalalScans/1.0 (contact: $email)';
  }

  Future<ProductLookupResult> lookup(String barcode) async {
    final normalizedBarcode = barcode.trim();
    if (normalizedBarcode.isEmpty) {
      return const ProductLookupResult.failure('Barcode is empty.');
    }

    final uri = Uri.https(
      'world.openfoodfacts.org',
      '/api/v2/product/${Uri.encodeComponent(normalizedBarcode)}.json',
    );
    final headers = {'User-Agent': userAgent};

    try {
      final client = _client;
      final Future<http.Response> request;
      if (client == null) {
        request = http.get(uri, headers: headers);
      } else {
        request = client.get(uri, headers: headers);
      }
      final response = await request.timeout(_requestTimeout);

      if (response.statusCode == 404) {
        return const ProductLookupResult.notFound();
      }
      if (response.statusCode != 200) {
        final message = response.statusCode == 429
            ? 'Open Food Facts is rate limiting requests. Wait a moment and retry.'
            : 'The product database returned HTTP ${response.statusCode}.';
        return ProductLookupResult.failure(
          message,
          statusCode: response.statusCode,
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return const ProductLookupResult.failure(
          'The product database returned an invalid response.',
        );
      }

      if (decoded['status'] == 0) {
        return const ProductLookupResult.notFound();
      }
      if (decoded['status'] != 1) {
        return const ProductLookupResult.failure(
          'The product database returned an invalid response.',
        );
      }

      final rawProduct = decoded['product'];
      if (rawProduct is! Map<String, dynamic>) {
        return const ProductLookupResult.failure(
          'The product database returned an invalid product record.',
        );
      }

      final product = Map<String, dynamic>.from(rawProduct);
      if (_isIncomplete(product)) {
        return ProductLookupResult.incomplete(product);
      }
      return ProductLookupResult.found(product);
    } on TimeoutException {
      return const ProductLookupResult.failure(
        'The product lookup timed out. Check your connection and try again.',
      );
    } on FormatException {
      return const ProductLookupResult.failure(
        'The product database returned invalid data.',
      );
    } on http.ClientException {
      return const ProductLookupResult.failure(
        'Could not connect to the product database. Check your connection and try again.',
      );
    } catch (error) {
      return ProductLookupResult.failure('The product lookup failed: $error');
    }
  }

  bool _isIncomplete(Map<String, dynamic> product) {
    final name = product['product_name']?.toString().trim() ?? '';
    final ingredientsEn =
        product['ingredients_text_en']?.toString().trim() ?? '';
    final ingredients = product['ingredients_text']?.toString().trim() ?? '';
    return name.isEmpty || (ingredientsEn.isEmpty && ingredients.isEmpty);
  }
}
