class ProductClassification {
  const ProductClassification(this.status, this.reason);

  final String status;
  final String reason;
}

class ProductStatusClassifier {
  static ProductClassification classify(Map<String, dynamic> product) {
    final labels = product['labels']?.toString().toLowerCase() ?? '';
    var rawIngredientText = product['ingredients_text_en']?.toString();
    if (rawIngredientText == null || rawIngredientText.isEmpty) {
      rawIngredientText = product['ingredients_text']?.toString();
    }
    final ingredientText =
        (rawIngredientText != null && rawIngredientText.isNotEmpty
                ? rawIngredientText
                : 'Not specified')
            .toLowerCase();

    if (labels.contains('halal') ||
        ingredientText.contains('halal') ||
        ingredientText.contains('halal gelatin')) {
      return const ProductClassification(
        'unknown',
        'Product data mentions halal, but certification is not independently verified',
      );
    }

    const haramKeywords = [
      'pork',
      'porcine',
      'lard',
      'bacon',
      'ham',
      'swine',
      'gelatin (pork)',
      'pork gelatin',
      'porcine gelatin',
      'alcohol',
      'ethanol',
      'wine',
      'beer',
      'rum',
      'vodka',
      'whiskey',
      'brandy',
      'liquor',
      'cider',
      'champagne',
      'e120',
      'carmine',
      'cochineal',
      'l-cysteine (e920)',
      'e920',
      'shellac',
      'e904',
    ];

    for (final word in haramKeywords) {
      if (ingredientText.contains(word)) {
        return ProductClassification(
          'haram',
          'Contains Haram ingredient: ${_capitalizeFirst(word)}',
        );
      }
    }

    const doubtfulKeywords = [
      'gelatin',
      'e441',
      'rennet',
      'pepsin',
      'enzymes',
      'mono- and diglycerides',
      'monoglycerides',
      'diglycerides',
      'e471',
      'glycerin',
      'glycerol',
      'e422',
      'e542',
      'whey',
    ];

    for (final word in doubtfulKeywords) {
      if (ingredientText.contains(word)) {
        if (ingredientText.contains('halal gelatin') ||
            ingredientText.contains('fish gelatin')) {
          return const ProductClassification(
            'halal',
            'Gelatin from Halal/Fish source',
          );
        }
        return ProductClassification(
          'masbooh',
          'Contains Doubtful ingredient: ${_capitalizeFirst(word)}',
        );
      }
    }

    if (labels.contains('vegan') ||
        labels.contains('vegetarian') ||
        ingredientText.contains('vegan')) {
      return const ProductClassification(
        'unknown',
        'Vegan or vegetarian labeling alone does not confirm halal status',
      );
    }

    if (ingredientText.isNotEmpty && ingredientText != 'not specified') {
      return const ProductClassification(
        'unknown',
        'Ingredients are listed, but this check cannot confirm halal status',
      );
    }

    return const ProductClassification(
      'unknown',
      'Ingredients missing or unclear',
    );
  }

  static String displayLabel(Map<String, dynamic> product) {
    return displayLabelFor(classify(product), product);
  }

  static String displayLabelFor(
    ProductClassification classification,
    Map<String, dynamic> product,
  ) {
    if (classification.status == 'halal' ||
        (classification.status == 'unknown' &&
            (product['labels']?.toString().toLowerCase() ?? '').contains(
              'halal',
            ))) {
      return 'Labelled halal';
    }
    if (classification.status == 'haram') return 'Haram';
    if (classification.status == 'masbooh') return 'Doubtful';
    return 'Not verified';
  }

  static String _capitalizeFirst(String value) =>
      value.isEmpty ? value : '${value[0].toUpperCase()}${value.substring(1)}';
}
