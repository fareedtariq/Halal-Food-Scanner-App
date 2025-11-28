import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// IMPORTANT: Make sure this path matches your actual folder structure
// If your folder is 'Home' (capital H), use: import '../../Home/controller/home_controller.dart';
// If your folder is 'home' (lowercase h), use: import '../../home/controller/home_controller.dart';
import '../../home/controller/home_controller.dart';

class ProductController extends GetxController {
  var productData = <String, dynamic>{}.obs;
  var isLoading = true.obs;
  var isFavorite = false.obs;

  /// Fetch product details by barcode
  Future<void> fetchProduct(String barcode) async {
    try {
      isLoading.value = true;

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
          productData['barcode'] = barcode; // Add barcode to product data

          print('Product fetched successfully: ${productData['product_name']}');

          // Add this product to recently scanned in HomeController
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
        print('Found existing HomeController');
      } else {
        print('HomeController not registered, creating new instance with permanent: true');
        homeController = Get.put(HomeController(), permanent: true);
        // Wait for it to initialize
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
        'ingredients_text': productData['ingredients_text'] ?? '',
        'image_url': _getProductImageUrl(),
      };

      print('Product data prepared:');
      print('  - Name: ${scannedProduct['product_name']}');
      print('  - Barcode: ${scannedProduct['barcode']}');
      print('  - Labels: ${scannedProduct['labels']}');

      // Add to recently scanned
      homeController.addScannedProduct(scannedProduct);

      print('Product added successfully. Total products: ${homeController.recentlyScanned.length}');
    } catch (e, stackTrace) {
      print('Error adding to recently scanned: $e');
      print('Stack trace: $stackTrace');

      Get.snackbar(
        "Warning",
        "Product viewed but not added to history: $e",
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        duration: const Duration(seconds: 3),
      );
    }
  }

  /// Get product image URL
  String _getProductImageUrl() {
    try {
      // Try multiple possible image URL paths
      final images = productData['images'];
      final directUrl = productData['image_url'];
      final frontUrl = productData['image_front_url'];
      final smallUrl = productData['image_front_small_url'];

      print('Checking for product images...');
      print('Direct image_url: $directUrl');
      print('Front URL: $frontUrl');
      print('Small URL: $smallUrl');

      // Check nested images object
      if (images != null) {
        final frontDisplay = images['front']?['display']?.toString();
        final frontUrlNested = images['front']?['url']?.toString();
        final frontSmall = images['front']?['small']?.toString();

        print('Images.front.display: $frontDisplay');
        print('Images.front.url: $frontUrlNested');
        print('Images.front.small: $frontSmall');

        if (frontDisplay != null && frontDisplay.isNotEmpty) {
          print('Using front display image');
          return frontDisplay;
        }
        if (frontUrlNested != null && frontUrlNested.isNotEmpty) {
          print('Using front url image');
          return frontUrlNested;
        }
        if (frontSmall != null && frontSmall.isNotEmpty) {
          print('Using front small image');
          return frontSmall;
        }
      }

      // Fallback to direct URLs
      if (directUrl != null && directUrl.toString().isNotEmpty) {
        print('Using direct image_url');
        return directUrl.toString();
      }
      if (frontUrl != null && frontUrl.toString().isNotEmpty) {
        print('Using image_front_url');
        return frontUrl.toString();
      }
      if (smallUrl != null && smallUrl.toString().isNotEmpty) {
        print('Using image_front_small_url');
        return smallUrl.toString();
      }

      print('No image URL found');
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

  /// Halal / Haram status
  String get halalStatus {
    final labels = productData['labels']?.toString().toLowerCase() ?? '';
    final ingredients = productData['ingredients_text']?.toString().toLowerCase() ?? '';

    if (labels.contains('halal')) {
      return 'halal';
    } else if (labels.contains('vegan') || labels.contains('vegetarian')) {
      return 'halal';
    } else if (ingredients.contains('pork') ||
        ingredients.contains('alcohol') ||
        ingredients.contains('gelatin')) {
      return 'haram';
    }
    return 'unknown';
  }

  /// Get halal status color
  Color get halalStatusColor {
    final status = halalStatus;
    if (status == 'halal') return Colors.green;
    if (status == 'haram') return Colors.red;
    return Colors.orange;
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
        return '${value.toString()} g';
      }
    } catch (e) {
      print('Error getting nutrient $key: $e');
    }
    return 'N/A';
  }

  /// Ingredients & allergens
  String get ingredients {
    final text = productData['ingredients_text']?.toString() ?? '';
    return text.isNotEmpty ? text : 'Not specified';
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

  String get novaGroup {
    final group = productData['nova_group']?.toString() ?? '';
    return group.isNotEmpty ? 'Group $group' : 'N/A';
  }

  String get greenScore {
    final score = productData['ecoscore_score']?.toString() ?? '';
    return score.isNotEmpty ? '$score/100' : 'N/A';
  }
}