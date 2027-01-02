import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:openfoodfacts/openfoodfacts.dart';

class ProductCatalogApiException implements Exception {
  const ProductCatalogApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class ProductSearchPage {
  const ProductSearchPage({required this.products, required this.hasMore});

  final List<Product> products;
  final bool hasMore;
}

class ProductCatalogApi {
  ProductCatalogApi({http.Client? client, Uri? baseUri})
    : _client = client,
      _baseUri = _resolveBaseUri(baseUri);

  static const _configuredBaseUrl = String.fromEnvironment(
    'PRODUCT_API_BASE_URL',
  );
  static const _requestTimeout = Duration(seconds: 10);

  final http.Client? _client;
  final Uri _baseUri;

  static Uri _resolveBaseUri(Uri? baseUri) {
    if (baseUri != null) return _ensureTrailingSlash(baseUri);
    if (_configuredBaseUrl.isNotEmpty) {
      return _ensureTrailingSlash(Uri.parse(_configuredBaseUrl));
    }

    final host = defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : '127.0.0.1';
    return Uri.parse('http://$host:3000/api/v1/');
  }

  static Uri _ensureTrailingSlash(Uri uri) {
    if (uri.path.endsWith('/')) return uri;
    return uri.replace(path: '${uri.path}/');
  }

  Future<ProductSearchPage> search({
    required String query,
    required int page,
    required int pageSize,
  }) async {
    final uri = _baseUri
        .resolve('products/search')
        .replace(
          queryParameters: {
            'q': query,
            'page': '$page',
            'pageSize': '$pageSize',
          },
        );
    final response = await _get(uri);
    final decoded = _decodeObject(response);
    final rawProducts = decoded['products'];
    if (rawProducts is! List) {
      throw const ProductCatalogApiException(
        'The product catalog returned an invalid search response.',
      );
    }

    final products = <Product>[];
    for (final item in rawProducts) {
      if (item is Map) {
        products.add(Product.fromJson(Map<String, dynamic>.from(item)));
      }
    }
    return ProductSearchPage(
      products: products,
      hasMore: decoded['hasMore'] == true,
    );
  }

  Future<Map<String, dynamic>?> lookupBarcode(String barcode) async {
    final uri = _baseUri.resolve('products/${Uri.encodeComponent(barcode)}');
    final response = await _get(uri, allowNotFound: true);
    if (response.statusCode == 404) return null;

    final decoded = _decodeObject(response);
    if (decoded['status'] == 'product_not_found') return null;
    final product = decoded['product'];
    if (decoded['status'] != 'product_found' || product is! Map) {
      throw const ProductCatalogApiException(
        'The product catalog returned an invalid product record.',
      );
    }
    return Map<String, dynamic>.from(product);
  }

  Future<http.Response> _get(Uri uri, {bool allowNotFound = false}) async {
    final headers = const {'Accept': 'application/json'};
    final client = _client;
    final response =
        await (client == null
                ? http.get(uri, headers: headers)
                : client.get(uri, headers: headers))
            .timeout(_requestTimeout);

    if (response.statusCode == 200 ||
        (allowNotFound && response.statusCode == 404)) {
      return response;
    }
    throw ProductCatalogApiException(
      'The product catalog returned HTTP ${response.statusCode}.',
      statusCode: response.statusCode,
    );
  }

  Map<String, dynamic> _decodeObject(http.Response response) {
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const ProductCatalogApiException(
        'The product catalog returned invalid data.',
      );
    }
    return decoded;
  }
}
