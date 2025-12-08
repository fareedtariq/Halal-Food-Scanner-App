import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../home/controller/home_controller.dart';

class ProductController extends GetxController {
  var productData = <String, dynamic>{}.obs;
  var isLoading = true.obs;
  var isFavorite = false.obs;

  // NEW: Variable to explain WHY a status was chosen (e.g. "Contains E120")
  var statusReason = "".obs;

  /// Fetch product details by barcode
  Future<void> fetchProduct(String barcode) async {
    try {
      isLoading.value = true;
      statusReason.value = ""; // Reset reason on new fetch

      final response = await http.get(
        Uri.parse("https://world.openfoodfacts.org/api/v2/product/$barcode.json"),
        headers: {
          "User-Agent": "HalalScanner/1.0 (fareedtariq119@gmail.com)",
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data['product'] != null) {
          productData.value = data['product'];
          productData['barcode'] = barcode;

          print('Product fetched successfully: ${productData['product_name']}');

          // Add this product to recently scanned
          await _addToRecentlyScanned();
        } else {
          productData.value = {};
          Get.snackbar(
            "Not Found",
            "Product not found in OpenFoodFacts",
            backgroundColor: Colors.orange,
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
            margin: const EdgeInsets.all(16),
            borderRadius: 12,
          );
        }
      } else {
        Get.snackbar(
          "Error",
          "Server returned ${response.statusCode}",
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        "Failed to fetch product data: $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
      print('Fetch error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Add product to recently scanned list in HomeController
  Future<void> _addToRecentlyScanned() async {
    try {
      print('Attempting to add product to recently scanned...');

      // Try to get existing HomeController
      HomeController? homeController;

      if (Get.isRegistered<HomeController>()) {
        homeController = Get.find<HomeController>();
      } else {
        homeController = Get.put(HomeController(), permanent: true);
        await Future.delayed(const Duration(milliseconds: 300));
      }

      if (homeController == null) {
        throw Exception('Failed to get or create HomeController');
      }

      // Prepare product data for recently scanned
      final scannedProduct = {
        'product_name': productData['product_name'] ?? 'Unknown Product',
        'barcode': productData['barcode'] ?? '',
        'quantity': productData['quantity'] ?? 'N/A',
        'labels': productData['labels'] ?? '',
        'ingredients_text': ingredients,
        'image_url': productImageUrl,
      };

      homeController.addScannedProduct(scannedProduct);
      print('Product added successfully to history.');
    } catch (e, stackTrace) {
      print('Error adding to recently scanned: $e');
      print('Stack trace: $stackTrace');
    }
  }

  /// Get product image URL
  String get productImageUrl {
    try {
      final images = productData['images'];
      final directUrl = productData['image_url'];
      final frontUrl = productData['image_front_url'];
      final smallUrl = productData['image_front_small_url'];

      if (images != null) {
        final frontDisplay = images['front']?['display']?.toString();
        final frontUrlNested = images['front']?['url']?.toString();
        final frontSmall = images['front']?['small']?.toString();

        if (frontDisplay != null && frontDisplay.isNotEmpty) return frontDisplay;
        if (frontUrlNested != null && frontUrlNested.isNotEmpty) return frontUrlNested;
        if (frontSmall != null && frontSmall.isNotEmpty) return frontSmall;
      }

      if (directUrl != null && directUrl.toString().isNotEmpty) return directUrl.toString();
      if (frontUrl != null && frontUrl.toString().isNotEmpty) return frontUrl.toString();
      if (smallUrl != null && smallUrl.toString().isNotEmpty) return smallUrl.toString();
    } catch (e) {
      print('Error getting image URL: $e');
    }
    return '';
  }

  /// Toggle favorite
  void toggleFavorite() {
    isFavorite.value = !isFavorite.value;
    Get.snackbar(
      isFavorite.value ? "Added to Favorites" : "Removed from Favorites",
      productData['product_name'] ?? 'Product',
      backgroundColor: isFavorite.value ? Colors.red : Colors.grey,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 1),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  // --- INGREDIENTS GETTER ---
  String get ingredients {
    var text = productData['ingredients_text_en']?.toString();
    if (text == null || text.isEmpty) {
      text = productData['ingredients_text']?.toString();
    }
    return (text != null && text.isNotEmpty) ? text : 'Not specified';
  }

  // --- NEW & IMPROVED: ADVANCED HALAL STATUS LOGIC ---
  String get halalStatus {
    final labels = productData['labels']?.toString().toLowerCase() ?? '';
    final ingText = ingredients.toLowerCase();

    // ---- 1. HALAL LABEL (CERTIFIED) ----
    if (labels.contains('halal') ||
        ingText.contains('halal') ||
        ingText.contains('halal gelatin') ||
        ingText.contains('halal bovine gelatin')) {
      statusReason.value = "Halal Certified";
      return 'halal';
    }

    // ---- 2. ALWAYS HARAM INGREDIENTS ----
    final List<String> haramKeywords = [
      // Pork products
      'pork', 'porcine', 'lard', 'bacon', 'ham', 'swine', 'gelatin (pork)',
      'pork gelatin', 'porcine gelatin',

      // Alcohol
      'alcohol', 'ethanol', 'wine', 'beer', 'rum', 'vodka', 'whiskey',
      'brandy', 'liquor', 'cider', 'champagne',

      // Haram additives
      'e120', 'carmine', 'cochineal', // Red color from insects
      'l-cysteine (e920)', 'e920',     // Hair-derived
      'shellac', 'e904'
    ];

    for (var word in haramKeywords) {
      if (ingText.contains(word)) {
        statusReason.value = "Contains Haram ingredient: ${word.capitalizeFirst}";
        return 'haram';
      }
    }

    // ---- 3. MASBOOH (DOUBTFUL) INGREDIENTS ----
    final List<String> masboohKeywords = [
      'gelatin', // unknown source → doubtful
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
      'e542',   // bone phosphate
      'whey',   // may use animal rennet
    ];

    for (var word in masboohKeywords) {
      if (ingText.contains(word)) {
        // BUT: If gelatin is halal
        if (ingText.contains('halal gelatin') ||
            ingText.contains('bovine gelatin') ||
            ingText.contains('fish gelatin')) {
          statusReason.value = "Gelatin from Halal/Fish source";
          return 'halal';
        }

        statusReason.value = "Contains Doubtful ingredient: ${word.capitalizeFirst}";
        return 'masbooh';
      }
    }

    // ---- 4. VEGAN/VEGETARIAN = HALAL ----
    if (labels.contains('vegan') ||
        labels.contains('vegetarian') ||
        ingText.contains('vegan')) {
      statusReason.value = "Vegan/Vegetarian product — No animal ingredients";
      return 'halal';
    }

    // ---- 5. If ingredients exist & no problems detected → HALAL ----
    if (ingText.isNotEmpty && ingText != 'not specified') {
      statusReason.value = "No Haram or Doubtful ingredients detected";
      return 'halal';
    }

    // ---- 6. If missing → MASBOOH ----
    statusReason.value = "Ingredients missing or unclear";
    return 'masbooh';
  }


  /// Get halal status color
  Color get halalStatusColor {
    final status = halalStatus;
    if (status == 'halal') return const Color(0xFF2ECC71); // Green
    if (status == 'haram') return const Color(0xFFE74C3C); // Red
    return const Color(0xFFF39C12); // Orange for Masbooh
  }

  /// Nutrition values (per 100g)
  String get calories => _getNutrientValue('energy-kcal_100g');
  String get proteins => _getNutrientValue('proteins_100g');
  String get fats => _getNutrientValue('fat_100g');
  String get saturatedFat => _getNutrientValue('saturated-fat_100g');
  String get carbohydrates => _getNutrientValue('carbohydrates_100g');
  String get sugars => _getNutrientValue('sugars_100g');
  String get fiber => _getNutrientValue('fiber_100g');
  String get salt => _getNutrientValue('salt_100g');

  /// Helper method to get nutrient value
  String _getNutrientValue(String key) {
    try {
      final value = productData['nutriments']?[key];
      if (value != null) {
        return '${value.toString()}';
      }
    } catch (e) {
      print('Error getting nutrient $key: $e');
    }
    return '0';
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

  /// Basic info
  String get brands => (productData['brands'] ?? 'Unknown').toString();
  String get quantity => (productData['quantity'] ?? 'N/A').toString();
  String get packaging => (productData['packaging'] ?? 'N/A').toString();
  String get categories => (productData['categories'] ?? 'N/A').toString();
  String get labels => (productData['labels'] ?? 'N/A').toString();
  String get manufacturingPlaces => (productData['manufacturing_places'] ?? 'N/A').toString();
  String get stores => (productData['stores'] ?? 'N/A').toString();
  String get countries => (productData['countries'] ?? 'N/A').toString();
  String get url => (productData['url'] ?? '').toString();

  /// Scores
  String get nutriScore {
    final score = productData['nutriscore_grade']?.toString() ?? '';
    return score.isNotEmpty ? score.toUpperCase() : 'N/A';
  }

  String get nutriScoreDescription {
    final score = nutriScore.toUpperCase();
    switch (score) {
      case 'A': return 'Very good nutritional quality';
      case 'B': return 'Good nutritional quality';
      case 'C': return 'Average nutritional quality';
      case 'D': return 'Poor nutritional quality';
      case 'E': return 'Bad nutritional quality';
      default: return 'Nutritional score not available';
    }
  }

  String get novaGroup {
    final group = productData['nova_group']?.toString() ?? '';
    return group.isNotEmpty ? 'Group $group' : 'N/A';
  }

  String get greenScore {
    final score = productData['ecoscore_score']?.toString() ?? '';
    return score.isNotEmpty ? '$score/100' : 'N/A';
  }
}