import 'package:flutter_test/flutter_test.dart';
import 'package:halal_scanner/services/product_catalog_api.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('ProductCatalogApi', () {
    test('searches the local API and parses paginated products', () async {
      final client = MockClient((request) async {
        expect(request.url.origin, 'http://catalog.test');
        expect(request.url.path, '/api/v1/products/search');
        expect(request.url.queryParameters, {
          'q': 'halal snack',
          'page': '2',
          'pageSize': '20',
        });
        return http.Response(
          '{"products":[{"code":"123","product_name":"Sample snack"}],"page":2,"pageSize":20,"hasMore":true}',
          200,
        );
      });
      final api = ProductCatalogApi(
        client: client,
        baseUri: Uri.parse('http://catalog.test/api/v1'),
      );

      final result = await api.search(
        query: 'halal snack',
        page: 2,
        pageSize: 20,
      );

      expect(result.products, hasLength(1));
      expect(result.products.single.productName, 'Sample snack');
      expect(result.hasMore, isTrue);
    });

    test('looks up encoded barcodes from the local database API', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/api/v1/products/ab%2F123');
        return http.Response(
          '{"status":"product_found","product":{"code":"ab/123","product_name":"Sample food"}}',
          200,
        );
      });
      final api = ProductCatalogApi(
        client: client,
        baseUri: Uri.parse('http://catalog.test/api/v1'),
      );

      final product = await api.lookupBarcode('ab/123');

      expect(product?['product_name'], 'Sample food');
    });

    test('returns null for a product absent from the local catalog', () async {
      final client = MockClient(
        (_) async => http.Response('{"status":"product_not_found"}', 404),
      );
      final api = ProductCatalogApi(
        client: client,
        baseUri: Uri.parse('http://catalog.test/api/v1'),
      );

      expect(await api.lookupBarcode('0000000000000'), isNull);
    });
  });
}
