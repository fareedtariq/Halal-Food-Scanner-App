import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:openfoodfacts/openfoodfacts.dart'; // Required for Product model
import '../../home/controller/history_controller.dart';
import '../../home/controller/home_controller.dart';

class ProductController extends GetxController {
  var productData = <String, dynamic>{}.obs;
  var isLoading = true.obs;
  var isFavorite = false.obs;

  // Variable to explain WHY a status was chosen (e.g. "Contains E120")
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

          print('✅ Product fetched successfully: ${productData['product_name']}');

          // ======================================================
          // 👇 SAFE SAVE TO HISTORY
          // ======================================================
          try {
            final cleanProduct = Product(
              barcode: barcode,
              productName: data['product']['product_name'] ?? 'Unknown Product',
              brands: data['product']['brands'] ?? '',
              imageFrontSmallUrl: data['product']['image_front_small_url'] ?? '',
              nutriscore: data['product']['nutriscore_grade'] ?? '',
            );

            Get.put(HistoryController()).addToHistory(cleanProduct);
          } catch (e) {
            print("⚠️ History Save Warning: $e");
          }
          // ======================================================

          await _addToRecentlyScanned();

        } else {
          productData.value = {};
          _showErrorSnackbar("Not Found", "Product not found in database");
        }
      } else {
        _showErrorSnackbar("Error", "Server returned ${response.statusCode}");
      }
    } catch (e) {
      _showErrorSnackbar("Connection Error", "Failed to connect: $e");
      print('Fetch error: $e');
    } finally {
      isLoading.value = false;
    }
  }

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
        };

        homeController.addScannedProduct(scannedProduct);
      }
    } catch (e) {
      print('❌ Error adding to recently scanned: $e');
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
  List<Map<String, dynamic>> parseIngredientsWithPercentages(String ingredientsText) {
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

        if(nameOnly.isNotEmpty) {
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
    final labels = productData['labels']?.toString().toLowerCase() ?? '';
    final ingText = ingredients.toLowerCase();

    // 1. HALAL CERTIFIED
    if (labels.contains('halal') ||
        ingText.contains('halal') ||
        ingText.contains('halal gelatin')) {
      statusReason.value = "Halal Certified";
      return 'halal';
    }

    // 2. HARAM
    final List<String> haramKeywords = [
      'pork', 'porcine', 'lard', 'bacon', 'ham', 'swine', 'gelatin (pork)',
      'pork gelatin', 'porcine gelatin', 'alcohol', 'ethanol', 'wine', 'beer',
      'rum', 'vodka', 'whiskey', 'brandy', 'liquor', 'cider', 'champagne',
      'e120', 'carmine', 'cochineal', 'l-cysteine (e920)', 'e920', 'shellac', 'e904'
    ];

    for (var word in haramKeywords) {
      if (ingText.contains(word)) {
        statusReason.value = "Contains Haram ingredient: ${word.capitalizeFirst}";
        return 'haram';
      }
    }

    // 3. MASHBOOH
    final List<String> masboohKeywords = [
      'gelatin', 'e441', 'rennet', 'pepsin', 'enzymes', 'mono- and diglycerides',
      'monoglycerides', 'diglycerides', 'e471', 'glycerin', 'glycerol', 'e422',
      'e542', 'whey'
    ];

    for (var word in masboohKeywords) {
      if (ingText.contains(word)) {
        if (ingText.contains('halal gelatin') || ingText.contains('fish gelatin')) {
          statusReason.value = "Gelatin from Halal/Fish source";
          return 'halal';
        }
        statusReason.value = "Contains Doubtful ingredient: ${word.capitalizeFirst}";
        return 'masbooh';
      }
    }

    // 4. VEGAN/VEGETARIAN
    if (labels.contains('vegan') || labels.contains('vegetarian') || ingText.contains('vegan')) {
      statusReason.value = "Vegan/Vegetarian product — No animal ingredients";
      return 'halal';
    }

    // 5. DEFAULT
    if (ingText.isNotEmpty && ingText != 'not specified') {
      statusReason.value = "No Haram or Doubtful ingredients detected";
      return 'halal';
    }

    statusReason.value = "Ingredients missing or unclear";
    return 'masbooh';
  }

  Color get halalStatusColor {
    final status = halalStatus;
    if (status == 'halal') return const Color(0xFF2ECC71); // Green
    if (status == 'haram') return const Color(0xFFE74C3C); // Red
    return const Color(0xFFF39C12); // Orange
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

  String get nutriScore => (productData['nutriscore_grade']?.toString() ?? '').toUpperCase();

  String get nutriScoreDescription {
    switch (nutriScore) {
      case 'A': return 'Very good nutritional quality';
      case 'B': return 'Good nutritional quality';
      case 'C': return 'Average nutritional quality';
      case 'D': return 'Poor nutritional quality';
      case 'E': return 'Bad nutritional quality';
      default: return 'Nutritional score not available';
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