import 'package:flutter_test/flutter_test.dart';
import 'package:halal_scanner/services/product_lookup_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ProductLookupService', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('uses API v3.6 and requests focused fields', () async {
      final client = MockClient((request) async {
        expect(request.url.path, contains('/api/v3.6/product/12345.json'));
        expect(request.url.queryParameters['fields'], contains('ingredients'));
        expect(request.headers['user-agent'], 'HalalScans/1.0');
        return http.Response(
          '{"status":"product_found","product":{"product_name":"Test food","ingredients_text":"flour, water","completeness":0.9}}',
          200,
        );
      });

      final result = await ProductLookupService(client: client).lookup('12345');

      expect(result.outcome, ProductLookupOutcome.found);
      expect(result.product?['completeness'], 0.9);
    });

    test('classifies a complete product as found', () async {
      final client = MockClient(
        (_) async => http.Response(
          '{"status":1,"product":{"product_name":"Test food","ingredients_text":"flour, water"}}',
          200,
        ),
      );
      final service = ProductLookupService(client: client);

      final result = await service.lookup('12345');

      expect(result.outcome, ProductLookupOutcome.found);
      expect(result.product?['product_name'], 'Test food');
    });

    test(
      'keeps a catalog product with missing ingredients as incomplete',
      () async {
        final client = MockClient(
          (_) async => http.Response(
            '{"status":1,"product":{"product_name":"Test food"}}',
            200,
          ),
        );
        final service = ProductLookupService(client: client);

        final result = await service.lookup('12345');

        expect(result.outcome, ProductLookupOutcome.incomplete);
        expect(result.product?['product_name'], 'Test food');
      },
    );

    test('classifies an explicit missing product as not found', () async {
      final client = MockClient(
        (_) async => http.Response('{"status":0,"product":null}', 200),
      );
      final service = ProductLookupService(client: client);

      final result = await service.lookup('12345');

      expect(result.outcome, ProductLookupOutcome.notFound);
    });

    test(
      'does not treat server and malformed responses as not found',
      () async {
        final serverClient = MockClient(
          (_) async => http.Response('unavailable', 503),
        );
        final serverResult = await ProductLookupService(
          client: serverClient,
        ).lookup('12345');

        final malformedClient = MockClient(
          (_) async => http.Response('not json', 200),
        );
        final malformedResult = await ProductLookupService(
          client: malformedClient,
        ).lookup('12345');

        expect(serverResult.outcome, ProductLookupOutcome.failure);
        expect(serverResult.statusCode, 503);
        expect(malformedResult.outcome, ProductLookupOutcome.failure);
      },
    );

    test(
      'classifies connection failures as recoverable lookup failures',
      () async {
        final client = MockClient(
          (_) async => throw http.ClientException('offline'),
        );

        final result = await ProductLookupService(
          client: client,
        ).lookup('12345');

        expect(result.outcome, ProductLookupOutcome.failure);
        expect(result.errorMessage, contains('Could not connect'));
      },
    );

    test('returns cached product when the API is offline', () async {
      final successClient = MockClient(
        (_) async => http.Response(
          '{"status":"product_found","product":{"product_name":"Cached food","ingredients_text":"flour, water"}}',
          200,
        ),
      );
      await ProductLookupService(client: successClient).lookup('cached-123');

      final offlineClient = MockClient(
        (_) async => throw http.ClientException('offline'),
      );
      final result = await ProductLookupService(
        client: offlineClient,
      ).lookup('cached-123');

      expect(result.outcome, ProductLookupOutcome.found);
      expect(result.isFromCache, isTrue);
      expect(result.product?['product_name'], 'Cached food');
    });
  });
}
