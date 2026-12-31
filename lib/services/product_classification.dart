enum ProductClassification { haram, doubtful, labelledHalal, notVerified }

class ProductClassificationResult {
  const ProductClassificationResult(this.classification, this.reason);

  final ProductClassification classification;
  final String reason;

  String get key => switch (classification) {
    ProductClassification.haram => 'haram',
    ProductClassification.doubtful => 'doubtful',
    ProductClassification.labelledHalal => 'labelled_halal',
    ProductClassification.notVerified => 'not_verified',
  };

  String get label => switch (classification) {
    ProductClassification.haram => 'Haram',
    ProductClassification.doubtful => 'Doubtful',
    ProductClassification.labelledHalal => 'Labelled halal',
    ProductClassification.notVerified => 'Not verified',
  };
}

class ProductClassifier {
  ProductClassifier._();

  static ProductClassificationResult classify({
    required String ingredients,
    required String labels,
  }) {
    final ingredientText = ingredients.toLowerCase();
    const haramTerms = [
      'pork',
      'porcine',
      'lard',
      'bacon',
      'ham',
      'swine',
      'pork gelatin',
      'porcine gelatin',
      'ethanol',
      'wine',
      'beer',
      'rum',
      'vodka',
      'whiskey',
      'brandy',
      'liquor',
      'champagne',
    ];
    for (final term in haramTerms) {
      if (_containsTerm(ingredientText, term)) {
        return ProductClassificationResult(
          ProductClassification.haram,
          'Potentially concerning ingredient listed: $term. Check the package and consult a qualified authority.',
        );
      }
    }
    if (RegExp(
      r'(?<![a-z0-9])(?:e120|e920|e904)(?![a-z0-9])',
    ).hasMatch(ingredientText)) {
      return const ProductClassificationResult(
        ProductClassification.doubtful,
        'An additive with potentially variable sourcing is listed. Check the package or contact the manufacturer.',
      );
    }

    const doubtfulTerms = [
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
    for (final term in doubtfulTerms) {
      if (_containsTerm(ingredientText, term)) {
        return ProductClassificationResult(
          ProductClassification.doubtful,
          'Ingredient source may vary: $term. Check the package or contact the manufacturer.',
        );
      }
    }

    final normalizedLabels = labels.toLowerCase();
    final hasExplicitHalalLabel =
        RegExp(r'\bhalal\b').hasMatch(normalizedLabels) &&
        !RegExp(r'\b(?:not|non)[\s-]*halal\b').hasMatch(normalizedLabels);
    if (hasExplicitHalalLabel) {
      return const ProductClassificationResult(
        ProductClassification.labelledHalal,
        'The product record lists a halal label. The label has not been independently checked.',
      );
    }

    return const ProductClassificationResult(
      ProductClassification.notVerified,
      'Available product information is not enough to verify its halal status.',
    );
  }

  static bool _containsTerm(String text, String term) =>
      RegExp('(?<![a-z0-9])${RegExp.escape(term)}(?![a-z0-9])').hasMatch(text);
}
