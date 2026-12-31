import 'package:flutter_test/flutter_test.dart';
import 'package:halal_scanner/features/product/controller/product_controller.dart';

void main() {
  group('ProductController halal status', () {
    late ProductController controller;

    setUp(() {
      controller = ProductController();
    });

    test('missing ingredients are not verified', () {
      controller.productData.value = {'product_name': 'Test food'};

      expect(controller.halalStatus, 'not_verified');
      expect(controller.statusReason.value, contains('not enough'));
    });

    test('an unclassified ingredient list is not presented as halal', () {
      controller.productData.value = {
        'product_name': 'Test food',
        'ingredients_text': 'flour, water, salt',
      };

      expect(controller.halalStatus, 'not_verified');
      expect(controller.statusReason.value, contains('not enough'));
    });

    test('a vegan label alone does not produce a halal status', () {
      controller.productData.value = {
        'product_name': 'Test food',
        'labels': 'vegan',
        'ingredients_text': 'flour, water',
      };

      expect(controller.halalStatus, 'not_verified');
      expect(controller.statusReason.value, contains('not enough'));
    });

    test('an ingredient keyword cannot establish labelled halal status', () {
      controller.productData.value = {
        'product_name': 'Test food',
        'ingredients_text': 'fish gelatin, flour',
      };

      expect(controller.halalStatus, 'doubtful');
    });

    test('an explicit product label is reported as labelled halal', () {
      controller.productData.value = {
        'product_name': 'Test food',
        'labels': 'en:halal',
        'ingredients_text': 'flour, water',
      };

      expect(controller.halalStatus, 'labelled_halal');
    });

    test(
      'a listed concerning ingredient takes precedence over a halal label',
      () {
        controller.productData.value = {
          'product_name': 'Test food',
          'labels': 'en:halal',
          'ingredients_text': 'pork, flour',
        };

        expect(controller.halalStatus, 'haram');
      },
    );
  });
}
