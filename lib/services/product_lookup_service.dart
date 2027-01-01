import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

enum ProductLookupOutcome { found, notFound, incomplete, failure }

class ProductLookupResult {
  final ProductLookupOutcome outcome;
  final Map<String, dynamic>? product;
  final String? errorMessage;
  final int? statusCode;
  final bool isFromCache;
  final bool isStale;

  const ProductLookupResult._({
    required this.outcome,
    this.product,
    this.errorMessage,
    this.statusCode,
    this.isFromCache = false,
    this.isStale = false,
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
  const ProductLookupResult.cached(
    ProductLookupOutcome outcome,
    Map<String, dynamic> product, {
    required bool isStale,
  }) : this._(
         outcome: outcome,
         product: product,
         isFromCache: true,
         isStale: isStale,
       );
}

class ProductLookupService {
  static const _requestTimeout = Duration(seconds: 10);
  static const _userAgent = 'HalalScans/1.0';
  static const _cacheFreshness = Duration(hours: 24);
  static const _cachePrefix = 'off_product_v3_';
  static const _fields =
      'code,product_name,brands,quantity,categories,categories_tags,'
      'labels,labels_tags,ingredients_text,ingredients_text_en,ingredients,'
      'ingredients_analysis_tags,allergens_tags,traces_tags,additives_tags,'
      'nutriments,nutriscore_grade,nova_group,ecoscore_grade,'
      'image_front_url,image_front_small_url,image_ingredients_url,'
      'image_ingredients_small_url,image_nutrition_url,'
      'image_nutrition_small_url,completeness,data_quality_tags,last_modified_t';

  final http.Client? _client;

  ProductLookupService({http.Client? client}) : _client = client;

  Future<ProductLookupResult> lookup(String barcode) async {
    final normalizedBarcode = barcode.trim();
    if (normalizedBarcode.isEmpty) {
      return const ProductLookupResult.failure('Barcode is empty.');
    }

    final uri = Uri.https(
      'world.openfoodfacts.org',
      '/api/v3.6/product/${Uri.encodeComponent(normalizedBarcode)}.json',
      {'fields': _fields},
    );
    const headers = {'User-Agent': _userAgent, 'Accept': 'application/json'};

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
      if (response.statusCode == 429 || response.statusCode == 503) {
        await Future<void>.delayed(const Duration(milliseconds: 750));
        final retry = client == null
            ? await http.get(uri, headers: headers).timeout(_requestTimeout)
            : await client.get(uri, headers: headers).timeout(_requestTimeout);
        if (retry.statusCode == 200) {
          return _parseAndCache(normalizedBarcode, retry.body);
        }
        final cached = await _readCache(normalizedBarcode);
        if (cached != null) return cached;
        return ProductLookupResult.failure(
          'The product database is temporarily unavailable.',
          statusCode: retry.statusCode,
        );
      }
      if (response.statusCode != 200) {
        final cached = await _readCache(normalizedBarcode);
        if (cached != null) return cached;
        return ProductLookupResult.failure(
          'The product database returned HTTP ${response.statusCode}.',
          statusCode: response.statusCode,
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return const ProductLookupResult.failure(
          'The product database returned an invalid response.',
        );
      }

      final status = decoded['status'];
      if (status == 0 ||
          status == 'product_not_found' ||
          decoded['status_verbose'] == 'product_not_found') {
        return const ProductLookupResult.notFound();
      }
      if (status != 1 &&
          status != 'product_found' &&
          decoded['status_verbose'] != 'product_found') {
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

      return _cacheAndClassify(normalizedBarcode, rawProduct);
    } on TimeoutException {
      final cached = await _readCache(normalizedBarcode);
      if (cached != null) return cached;
      return const ProductLookupResult.failure(
        'The product lookup timed out. Check your connection and try again.',
      );
    } on FormatException {
      final cached = await _readCache(normalizedBarcode);
      if (cached != null) return cached;
      return const ProductLookupResult.failure(
        'The product database returned invalid data.',
      );
    } on http.ClientException {
      final cached = await _readCache(normalizedBarcode);
      if (cached != null) return cached;
      return const ProductLookupResult.failure(
        'Could not connect to the product database. Check your connection and try again.',
      );
    } catch (error) {
      final cached = await _readCache(normalizedBarcode);
      if (cached != null) return cached;
      return ProductLookupResult.failure('The product lookup failed: $error');
    }
  }

  Future<ProductLookupResult> _parseAndCache(
    String barcode,
    String body,
  ) async {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      return const ProductLookupResult.failure(
        'The product database returned an invalid response.',
      );
    }
    final rawProduct = decoded['product'];
    if (rawProduct is! Map<String, dynamic>) {
      if (decoded['status'] == 0 || decoded['status'] == 'product_not_found') {
        return const ProductLookupResult.notFound();
      }
      return const ProductLookupResult.failure(
        'The product database returned an invalid product record.',
      );
    }
    return _cacheAndClassify(barcode, rawProduct);
  }

  Future<ProductLookupResult> _cacheAndClassify(
    String barcode,
    Map<String, dynamic> rawProduct,
  ) async {
    final product = Map<String, dynamic>.from(rawProduct);
    await _writeCache(barcode, product);
    if (_isIncomplete(product)) {
      return ProductLookupResult.incomplete(product);
    }
    return ProductLookupResult.found(product);
  }

  Future<void> _writeCache(String barcode, Map<String, dynamic> product) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      '$_cachePrefix$barcode',
      jsonEncode({
        'cachedAt': DateTime.now().millisecondsSinceEpoch,
        'product': product,
      }),
    );
  }

  Future<ProductLookupResult?> _readCache(String barcode) async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString('$_cachePrefix$barcode');
    if (encoded == null || encoded.isEmpty) return null;
    try {
      final decoded = jsonDecode(encoded);
      if (decoded is! Map<String, dynamic>) return null;
      final product = decoded['product'];
      if (product is! Map<String, dynamic>) return null;
      final cachedAt = decoded['cachedAt'];
      final timestamp = cachedAt is int
          ? cachedAt
          : int.tryParse(cachedAt?.toString() ?? '');
      final age = timestamp == null
          ? _cacheFreshness + const Duration(days: 1)
          : DateTime.now().difference(
              DateTime.fromMillisecondsSinceEpoch(timestamp),
            );
      final mapped = Map<String, dynamic>.from(product);
      return _isIncomplete(mapped)
          ? ProductLookupResult.cached(
              ProductLookupOutcome.incomplete,
              mapped,
              isStale: age > _cacheFreshness,
            )
          : ProductLookupResult.cached(
              ProductLookupOutcome.found,
              mapped,
              isStale: age > _cacheFreshness,
            );
    } on FormatException {
      return null;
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
