import 'package:flutter_test/flutter_test.dart';
import 'package:halal_scanner/features/product/controller/product_controller.dart';
import 'package:halal_scanner/features/product/controller/product_status_classifier.dart';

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

  group('ProductStatusClassifier display labels', () {
    test(
      'distinguishes a product halal label from verified classification',
      () {
        final product = {
          'labels': 'en:halal',
          'ingredients_text': 'flour, water, salt',
        };

        expect(ProductStatusClassifier.classify(product).status, 'unknown');
        expect(ProductStatusClassifier.displayLabel(product), 'Labelled halal');
      },
    );

    test('falls back to the general ingredient text when English is empty', () {
      final product = {
        'ingredients_text_en': '',
        'ingredients_text': 'pork gelatin',
      };

      expect(ProductStatusClassifier.classify(product).status, 'haram');
      expect(ProductStatusClassifier.displayLabel(product), 'Haram');
    });

    test('keeps ambiguous ingredients distinct from prohibited ones', () {
      final product = {'ingredients_text': 'milk, whey, flour'};

      expect(ProductStatusClassifier.classify(product).status, 'masbooh');
      expect(ProductStatusClassifier.displayLabel(product), 'Doubtful');
    });
  });
}
