import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:halal_scanner/services/backend_api_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('BackendApiService', () {
    test(
      'sends an authenticated profile request and parses its response',
      () async {
        final client = MockClient((request) async {
          expect(request.method, 'GET');
          expect(request.url.path, '/api/v1/profile');
          expect(request.headers['authorization'], 'Bearer test-token');
          return http.Response(
            jsonEncode({
              'profile': {'name': 'Amina', 'city': ''},
            }),
            200,
          );
        });
        final service = BackendApiService(
          client: client,
          baseUrl: 'https://api.example.test/api/v1',
          tokenProvider: () async => 'test-token',
        );

        expect(await service.getProfile(), {'name': 'Amina', 'city': ''});
      },
    );

    test('empty guest history does not send an unnecessary request', () async {
      var requestCount = 0;
      final service = BackendApiService(
        client: MockClient((_) async {
          requestCount++;
          return http.Response('{}', 200);
        }),
        baseUrl: 'https://api.example.test/api/v1',
        tokenProvider: () async => 'test-token',
      );

      expect(await service.syncGuestHistory([]), 0);
      expect(requestCount, 0);
    });

    test(
      'surfaces server errors instead of treating them as success',
      () async {
        final service = BackendApiService(
          client: MockClient(
            (_) async => http.Response(
              jsonEncode({
                'error': 'rate_limited',
                'message': 'Wait before retrying.',
              }),
              429,
            ),
          ),
          baseUrl: 'https://api.example.test/api/v1',
          tokenProvider: () async => 'test-token',
        );

        await expectLater(
          service.getFavorites(),
          throwsA(
            isA<BackendApiException>()
                .having((error) => error.statusCode, 'statusCode', 429)
                .having(
                  (error) => error.message,
                  'message',
                  'Wait before retrying.',
                ),
          ),
        );
      },
    );
  });
}
