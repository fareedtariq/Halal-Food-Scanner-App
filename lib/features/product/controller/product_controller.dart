import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:openfoodfacts/openfoodfacts.dart'; // Required for Product model
import '../../home/controller/history_controller.dart';
import '../../home/controller/home_controller.dart';
import '../../../services/product_lookup_service.dart';
import '../../../services/backend_api_service.dart';
import '../../../services/product_classification.dart';
import '../../authentication/controller/auth_flow_controller.dart';
import '../../authentication/controller/auth_flow_policy.dart';

class ProductController extends GetxController {
  final ProductLookupService _productLookupService = ProductLookupService();
  var productData = <String, dynamic>{}.obs;
  var isLoading = true.obs;
  var isFavorite = false.obs;
  var lookupErrorMessage = ''.obs;

  // Variable to explain WHY a status was chosen (e.g. "Contains E120")
  var statusReason = "".obs;

  /// Fetch product details by barcode
  Future<void> fetchProduct(
    String barcode, {
    Map<String, dynamic>? initialProduct,
  }) async {
    isLoading.value = true;
    lookupErrorMessage.value = '';
    productData.clear();
    statusReason.value = '';

    try {
      if (initialProduct != null) {
        await _setProduct(barcode, initialProduct);
      } else {
        final result = await _productLookupService.lookup(barcode);
        switch (result.outcome) {
          case ProductLookupOutcome.found:
          case ProductLookupOutcome.incomplete:
            await _setProduct(barcode, result.product!);
            break;
          case ProductLookupOutcome.notFound:
            break;
          case ProductLookupOutcome.failure:
            lookupErrorMessage.value =
                result.errorMessage ?? 'Could not load product data.';
            _showErrorSnackbar('Lookup unavailable', lookupErrorMessage.value);
            break;
        }
      }
    } catch (error) {
      lookupErrorMessage.value = 'Could not load product data: $error';
      _showErrorSnackbar('Lookup unavailable', lookupErrorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _setProduct(String barcode, Map<String, dynamic> product) async {
    final classification = ProductClassifier.classify(
      ingredients: _ingredientText(product),
      labels: product['labels']?.toString() ?? '',
    );
    productData.value = {
      ...product,
      'barcode': barcode,
      'classification': classification.key,
    };
    statusReason.value = classification.reason;

    try {
      final cleanProduct = Product(
        barcode: barcode,
        productName: product['product_name'] ?? 'Unknown Product',
        brands: product['brands'] ?? '',
        imageFrontSmallUrl: product['image_front_small_url'] ?? '',
        nutriscore: product['nutriscore_grade'] ?? '',
      );
      await Get.find<HistoryController>().addToHistory(
        cleanProduct,
        classification: classification.key,
      );
    } catch (error) {
      _showErrorSnackbar(
        'History unavailable',
        'This scan could not be saved locally: $error',
      );
    }

    await _addToRecentlyScanned();
    if (FirebaseAuth.instance.currentUser != null) {
      await _saveScanToAccount();
      await _refreshFavoriteState();
    } else {
      isFavorite.value = false;
    }
  }

  String _ingredientText(Map<String, dynamic> product) {
    final english = product['ingredients_text_en']?.toString().trim() ?? '';
    return english.isNotEmpty
        ? english
        : product['ingredients_text']?.toString() ?? '';
  }

  Future<void> _saveScanToAccount() async {
    try {
      await Get.find<BackendApiService>().recordScan(_productSnapshot());
    } on BackendApiException catch (error) {
      _showErrorSnackbar('History sync unavailable', error.message);
    }
  }

  Future<void> _refreshFavoriteState() async {
    try {
      final favorites = await Get.find<BackendApiService>().getFavorites();
      isFavorite.value = favorites.any(
        (favorite) => favorite['barcode']?.toString() == productData['barcode'],
      );
    } on BackendApiException catch (error) {
      isFavorite.value = false;
      _showErrorSnackbar('Favorites unavailable', error.message);
    }
  }

  Map<String, dynamic> _productSnapshot() => {
    'barcode': productData['barcode']?.toString() ?? '',
    'productName': productData['product_name']?.toString() ?? 'Unknown product',
    'brand': productData['brands']?.toString() ?? '',
    'imageUrl': productImageUrl,
    'classification': halalStatus,
  };

  /// Add product to recently scanned list in HomeController
  Future<void> _addToRecentlyScanned() async {
    try {
      HomeController? homeController;

      if (Get.isRegistered<HomeController>()) {
        homeController = Get.find<HomeController>();
      } else {
        homeController = Get.put(HomeController(), permanent: true);
      }

      if (homeController != null) {
        final scannedProduct = {
          'product_name': productData['product_name'] ?? 'Unknown Product',
          'barcode': productData['barcode'] ?? '',
          'quantity': productData['quantity'] ?? 'N/A',
          'labels': productData['labels'] ?? '',
          'ingredients_text': ingredients,
          'image_url': productImageUrl,
          'classification': halalStatus,
        };

        homeController.addScannedProduct(scannedProduct);
      }
    } catch (e) {
      _showErrorSnackbar('Could not update recent scans', e.toString());
    }
  }

  // --- GETTERS ---

  String get productImageUrl {
    try {
      final images = productData['images'];
      final frontDisplay = images?['front']?['display']?.toString();
      if (frontDisplay != null && frontDisplay.isNotEmpty) return frontDisplay;

      final small = productData['image_front_small_url']?.toString();
      if (small != null && small.isNotEmpty) return small;

      final front = productData['image_front_url']?.toString();
      if (front != null && front.isNotEmpty) return front;

      final direct = productData['image_url']?.toString();
      if (direct != null && direct.isNotEmpty) return direct;
    } catch (e) {
      print('Error parsing image URL: $e');
    }
    return '';
  }

  Future<void> toggleFavorite() async {
    if (FirebaseAuth.instance.currentUser == null) {
      AuthFlowController.requireAuthentication(
        const AuthFlowRequest(action: ProtectedAction.favorite),
      );
      return;
    }

    await toggleFavoriteAfterAuthentication();
  }

  Future<void> toggleFavoriteAfterAuthentication() async {
    if (FirebaseAuth.instance.currentUser == null) return;
    final wasFavorite = isFavorite.value;
    try {
      if (wasFavorite) {
        await Get.find<BackendApiService>().removeFavorite(
          productData['barcode']?.toString() ?? '',
        );
      } else {
        await Get.find<BackendApiService>().saveFavorite(_productSnapshot());
      }
      isFavorite.value = !wasFavorite;
      Get.snackbar(
        isFavorite.value ? 'Saved to favorites' : 'Removed from favorites',
        (productData['product_name'] ?? 'Product').toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } on BackendApiException catch (error) {
      _showErrorSnackbar('Favorite not saved', error.message);
    }
  }

  Future<bool> submitFeedback(String message) async {
    final trimmedMessage = message.trim();
    if (trimmedMessage.isEmpty) {
      _showErrorSnackbar('Feedback required', 'Enter details about the issue.');
      return false;
    }
    if (FirebaseAuth.instance.currentUser == null) {
      AuthFlowController.requireAuthentication(
        AuthFlowRequest(
          action: ProtectedAction.feedback,
          payload: {
            'message': trimmedMessage,
            'barcode': productData['barcode']?.toString() ?? '',
          },
        ),
      );
      return false;
    }

    try {
      await Get.find<BackendApiService>().sendFeedback(
        message: trimmedMessage,
        barcode: productData['barcode']?.toString() ?? '',
      );
      Get.snackbar(
        'Feedback submitted',
        'Thank you. Your report is pending review.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } on BackendApiException catch (error) {
      _showErrorSnackbar('Feedback not submitted', error.message);
      return false;
    }
  }

  String get ingredients {
    var text = productData['ingredients_text_en']?.toString();
    if (text == null || text.isEmpty) {
      text = productData['ingredients_text']?.toString();
    }
    return (text != null && text.isNotEmpty) ? text : 'Not specified';
  }

  List<dynamic> get ingredientsListDetailed {
    return productData['ingredients'] ?? [];
  }

  // --- UPDATED: PARSE INGREDIENTS (CLEANER) ---
  // This removes empty stars, underscores, and small garbage text
  List<Map<String, dynamic>> parseIngredientsWithPercentages(
    String ingredientsText,
  ) {
    List<Map<String, dynamic>> result = [];

    // Split by comma
    List<String> parts = ingredientsText.split(',');

    for (String part in parts) {
      // 1. Basic Clean
      part = part.trim();

      // 2. Remove specific junk characters (*, _, -)
      String cleanName = part.replaceAll(RegExp(r'[\*_]'), '');
      cleanName = cleanName.trim();

      // 3. Skip if empty or too short (garbage data)
      if (cleanName.isEmpty || cleanName.length < 2) continue;

      // 4. Extract Percentage if exists
      RegExp percentageRegex = RegExp(r'\(?(\d+(?:\.\d+)?)\s*%\)?');
      Match? match = percentageRegex.firstMatch(cleanName);

      if (match != null) {
        String percentage = match.group(1)!;
        String nameOnly = cleanName.replaceAll(percentageRegex, '').trim();
        // Final cleanup of name
        nameOnly = nameOnly.replaceAll(RegExp(r'[\._]'), '').trim();

        if (nameOnly.isNotEmpty) {
          result.add({'name': nameOnly, 'percentage': percentage});
        }
      } else {
        String nameOnly = cleanName.replaceAll(RegExp(r'[\._]'), '').trim();
        if (nameOnly.isNotEmpty) {
          result.add({'name': nameOnly, 'percentage': ''});
        }
      }
    }
    return result;
  }

  // --- HALAL STATUS LOGIC ---
  String get halalStatus {
    final result = ProductClassifier.classify(
      ingredients: ingredients == 'Not specified' ? '' : ingredients,
      labels: labels,
    );
    statusReason.value = result.reason;
    return result.key;
  }

  Color get halalStatusColor {
    final status = halalStatus;
    if (status == 'labelled_halal') return const Color(0xFF26714D);
    if (status == 'haram') return const Color(0xFFE74C3C); // Red
    if (status == 'doubtful') return const Color(0xFFB77C17);
    return const Color(0xFF51605B);
  }

  // --- NUTRITION ---
  String get calories => _getNutrientValue('energy-kcal_100g');
  String get proteins => _getNutrientValue('proteins_100g');
  String get fats => _getNutrientValue('fat_100g');
  String get saturatedFat => _getNutrientValue('saturated-fat_100g');
  String get carbohydrates => _getNutrientValue('carbohydrates_100g');
  String get sugars => _getNutrientValue('sugars_100g');
  String get fiber => _getNutrientValue('fiber_100g');
  String get salt => _getNutrientValue('salt_100g');

  String _getNutrientValue(String key) {
    try {
      final value = productData['nutriments']?[key];
      if (value != null) {
        double numValue = double.parse(value.toString());
        return numValue.toStringAsFixed(2);
      }
    } catch (e) {
      // print('Error getting nutrient $key');
    }
    return 'N/A';
  }

  String get allergens {
    final traces = productData['traces']?.toString() ?? '';
    final allergens = productData['allergens']?.toString() ?? '';

    if (allergens.isNotEmpty && traces.isNotEmpty) {
      return '$allergens, $traces';
    } else if (allergens.isNotEmpty) {
      return allergens;
    } else if (traces.isNotEmpty) {
      return traces;
    }
    return 'None';
  }

  // Basic Info
  String get brands => (productData['brands'] ?? 'Unknown').toString();
  String get quantity => (productData['quantity'] ?? 'N/A').toString();
  String get packaging => (productData['packaging'] ?? 'N/A').toString();
  String get categories => (productData['categories'] ?? 'N/A').toString();
  String get labels => (productData['labels'] ?? 'N/A').toString();

  String get nutriScore =>
      (productData['nutriscore_grade']?.toString() ?? '').toUpperCase();

  String get nutriScoreDescription {
    switch (nutriScore) {
      case 'A':
        return 'Very good nutritional quality';
      case 'B':
        return 'Good nutritional quality';
      case 'C':
        return 'Average nutritional quality';
      case 'D':
        return 'Poor nutritional quality';
      case 'E':
        return 'Bad nutritional quality';
      default:
        return 'Nutritional score not available';
    }
  }

  void _showErrorSnackbar(String title, String message) {
    Get.snackbar(
      title,
      message,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }
}
