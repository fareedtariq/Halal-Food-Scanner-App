import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:halal_scanner/services/open_food_facts_search_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('OpenFoodFactsSearchService', () {
    test(
      'searches all product categories only with the submitted query',
      () async {
        final client = MockClient((request) async {
          expect(request.url.path, '/cgi/search.pl');
          expect(request.url.queryParameters['search_terms'], 'oat milk');
          expect(request.url.queryParameters['page'], '2');
          expect(request.url.queryParameters['page_size'], '20');
          expect(request.url.queryParameters.containsKey('tag'), isFalse);
          expect(
            request.headers['User-Agent'],
            'HalalScans/1.0 (contact: scans@example.test)',
          );
          return http.Response(
            jsonEncode({
              'products': [
                {
                  'code': '0123456789012',
                  'product_name': 'Oat Drink',
                  'brands': 'Example',
                  'quantity': '1 L',
                  'image_front_small_url':
                      'https://images.example.test/item.jpg',
                  'nutriscore_grade': 'b',
                },
              ],
            }),
            200,
          );
        });

        final products = await OpenFoodFactsSearchService(
          client: client,
          contactEmail: 'scans@example.test',
        ).search(query: ' oat milk ', page: 2, pageSize: 20);

        expect(products.single.barcode, '0123456789012');
        expect(products.single.name, 'Oat Drink');
        expect(products.single.nutriScore, 'b');
      },
    );

    test('surfaces rate limits with the server retry delay', () async {
      final service = OpenFoodFactsSearchService(
        client: MockClient(
          (_) async => http.Response('{}', 429, headers: {'retry-after': '8'}),
        ),
        contactEmail: 'scans@example.test',
      );

      await expectLater(
        service.search(query: 'bread', page: 1, pageSize: 20),
        throwsA(
          isA<OpenFoodFactsSearchException>()
              .having((error) => error.statusCode, 'statusCode', 429)
              .having(
                (error) => error.retryAfter,
                'retryAfter',
                const Duration(seconds: 8),
              ),
        ),
      );
    });

    test('reports request timeouts and invalid response data', () async {
      final timeoutService = OpenFoodFactsSearchService(
        client: MockClient((_) => Completer<http.Response>().future),
        contactEmail: 'scans@example.test',
        timeout: const Duration(milliseconds: 1),
      );
      await expectLater(
        timeoutService.search(query: 'bread', page: 1, pageSize: 20),
        throwsA(isA<OpenFoodFactsSearchException>()),
      );

      final invalidResponseService = OpenFoodFactsSearchService(
        client: MockClient((_) async => http.Response('not json', 200)),
        contactEmail: 'scans@example.test',
      );
      await expectLater(
        invalidResponseService.search(query: 'bread', page: 1, pageSize: 20),
        throwsA(
          isA<OpenFoodFactsSearchException>().having(
            (error) => error.message,
            'message',
            contains('invalid search data'),
          ),
        ),
      );
    });
  });
}
