import 'package:flutter_test/flutter_test.dart';
import 'package:halal_scanner/features/product/controller/product_controller.dart';

void main() {
  group('ProductController halal status', () {
    late ProductController controller;

    setUp(() {
      controller = ProductController();
    });

    test('missing ingredients produce an unknown status', () {
      controller.productData.value = {'product_name': 'Test food'};

      expect(controller.halalStatus, 'unknown');
      expect(controller.statusReason.value, contains('missing or unclear'));
    });

    test('an unclassified ingredient list is not presented as halal', () {
      controller.productData.value = {
        'product_name': 'Test food',
        'ingredients_text': 'flour, water, salt',
      };

      expect(controller.halalStatus, 'unknown');
      expect(controller.statusReason.value, contains('cannot confirm halal'));
    });

    test('a vegan label alone does not produce a halal status', () {
      controller.productData.value = {
        'product_name': 'Test food',
        'labels': 'vegan',
        'ingredients_text': 'flour, water',
      };

      expect(controller.halalStatus, 'unknown');
      expect(controller.statusReason.value, contains('does not confirm halal'));
    });
  });
}
