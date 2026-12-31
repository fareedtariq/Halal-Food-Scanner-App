import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:halal_scanner/features/home/controller/search_controller.dart';
import 'package:halal_scanner/services/open_food_facts_search_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('name lookup is sent only after the user submits a search', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    var requestCount = 0;
    final controller = SearchController(
      searchService: OpenFoodFactsSearchService(
        contactEmail: 'scans@example.test',
        client: MockClient((_) async {
          requestCount++;
          return http.Response(
            jsonEncode({
              'products': [
                {'code': '123', 'product_name': 'Oat drink'},
              ],
            }),
            200,
          );
        }),
      ),
    );
    controller.onInit();

    controller.onSearchChanged('oat drink');
    await tester.pump(const Duration(milliseconds: 600));
    expect(requestCount, 0);

    await controller.searchAction('oat drink');
    expect(requestCount, 1);
    expect(controller.productList.single.name, 'Oat drink');
    controller.onClose();
  });
}
