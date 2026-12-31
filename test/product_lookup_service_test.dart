import 'package:flutter_test/flutter_test.dart';
import 'package:halal_scanner/services/product_lookup_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('ProductLookupService', () {
    test(
      'sends an identifying User-Agent with the configured contact email',
      () async {
        final client = MockClient((request) async {
          expect(
            request.headers['User-Agent'],
            'HalalScans/1.0 (contact: scans@example.test)',
          );
          return http.Response('{"status":0}', 200);
        });

        final result = await ProductLookupService(
          client: client,
          contactEmail: 'scans@example.test',
        ).lookup('12345');

        expect(result.outcome, ProductLookupOutcome.notFound);
      },
    );

    test('reports Open Food Facts rate limits distinctly', () async {
      final result = await ProductLookupService(
        client: MockClient((_) async => http.Response('{}', 429)),
      ).lookup('12345');

      expect(result.outcome, ProductLookupOutcome.failure);
      expect(result.errorMessage, contains('rate limiting'));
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
  });
}
