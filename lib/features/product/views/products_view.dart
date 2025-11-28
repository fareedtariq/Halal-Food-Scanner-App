import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/product_controller.dart';
import '../../home/controller/home_controller.dart';

class ProductDetailScreen extends StatelessWidget {
  final String barcode;

  const ProductDetailScreen({super.key, required this.barcode});

  @override
  Widget build(BuildContext context) {
    final ProductController controller = Get.put(ProductController());
    controller.fetchProduct(barcode);

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("Product Details"),
        backgroundColor: Colors.green.shade700,
        actions: [
          Obx(() => IconButton(
            icon: Icon(
              controller.isFavorite.value ? Icons.favorite : Icons.favorite_border,
              color: controller.isFavorite.value ? Colors.red : Colors.white,
            ),
            onPressed: controller.toggleFavorite,
          )),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              Get.snackbar(
                "Share Product",
                "${controller.productData['product_name'] ?? 'Product'}",
                backgroundColor: Colors.blue,
                colorText: Colors.white,
              );
            },
          ),
          // TEMPORARY TEST BUTTON - Remove after testing
          IconButton(
            icon: const Icon(Icons.bug_report),
            onPressed: () {
              print('=== MANUAL TEST ===');
              print('HomeController registered: ${Get.isRegistered<HomeController>()}');
              if (Get.isRegistered<HomeController>()) {
                final home = Get.find<HomeController>();
                print('Current products count: ${home.recentlyScanned.length}');

                // Try to add manually
                home.addScannedProduct({
                  'product_name': 'Manual Test Product',
                  'barcode': '999999',
                  'quantity': '100g',
                  'labels': 'halal',
                  'ingredients_text': 'test',
                });
              } else {
                print('HomeController NOT FOUND!');
              }
            },
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.productData.isEmpty) {
          return const Center(child: Text("Product not available"));
        }

        return DefaultTabController(
          length: 4,
          child: Column(
            children: [
              // Product Image
              Container(
                height: 250,
                width: double.infinity,
                color: Colors.grey.shade300,
                child: _buildProductImage(controller),
              ),

              const TabBar(
                labelColor: Colors.green,
                unselectedLabelColor: Colors.grey,
                indicatorColor: Colors.green,
                tabs: [
                  Tab(text: "Overview"),
                  Tab(text: "Nutrition"),
                  Tab(text: "Ingredients"),
                  Tab(text: "Stores/Info"),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    // Overview Tab
                    SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            controller.productData['product_name'] ?? 'Unknown Product',
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          _infoRow("Brand", controller.brands),
                          _infoRow("Quantity", controller.quantity),
                          _infoRow("Barcode", barcode),
                          _infoRow("Packaging", controller.packaging),
                          _infoRow("Labels", controller.labels),
                          _infoRow("Categories", controller.categories),
                          const SizedBox(height: 12),
                          // Halal/Haram badge
                          Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: controller.halalStatusColor,
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: Text(
                                controller.halalStatus.toUpperCase(),
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Nutrition Tab
                    SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _nutritionRow("Calories", controller.calories),
                          _nutritionRow("Proteins", controller.proteins),
                          _nutritionRow("Fats", controller.fats),
                          _nutritionRow("Saturated Fat", controller.saturatedFat),
                          _nutritionRow("Carbohydrates", controller.carbohydrates),
                          _nutritionRow("Sugars", controller.sugars),
                          _nutritionRow("Fiber", controller.fiber),
                          _nutritionRow("Salt", controller.salt),
                          const SizedBox(height: 16),
                          _infoRow("Nutri-Score", controller.nutriScore),
                          _infoRow("NOVA Group", controller.novaGroup),
                          _infoRow("Green-Score", controller.greenScore),
                        ],
                      ),
                    ),

                    // Ingredients Tab
                    SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Ingredients",
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text(controller.ingredients),
                          const SizedBox(height: 12),
                          const Text("Allergens",
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text(controller.allergens),
                        ],
                      ),
                    ),

                    // Stores/Info Tab
                    SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _infoRow("Manufacturing Places", controller.manufacturingPlaces),
                          _infoRow("Stores", controller.stores),
                          _infoRow("Countries Sold", controller.countries),
                          const SizedBox(height: 8),
                          if (controller.url.isNotEmpty)
                            GestureDetector(
                              onTap: () {
                                // You can use url_launcher to open the link
                              },
                              child: Text(
                                "Official Link",
                                style: TextStyle(
                                  color: Colors.blue.shade700,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Expanded(
            child: Text(value,
                textAlign: TextAlign.right,
                style: const TextStyle(color: Colors.black87)),
          ),
        ],
      ),
    );
  }

  Widget _nutritionRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value),
        ],
      ),
    );
  }

  /// Build product image with multiple fallback options
  Widget _buildProductImage(ProductController controller) {
    String? imageUrl;

    // Try multiple possible image URL paths from OpenFoodFacts
    try {
      final images = controller.productData['images'];
      final imageUrl1 = controller.productData['image_url'];
      final imageUrl2 = controller.productData['image_front_url'];
      final imageUrl3 = controller.productData['image_front_small_url'];

      if (images != null) {
        // Try different image paths
        imageUrl = images['front']?['display']?.toString() ??
            images['front']?['url']?.toString() ??
            images['front']?['small']?.toString();
      }

      // Fallback to direct image URLs
      imageUrl ??= imageUrl1?.toString() ??
          imageUrl2?.toString() ??
          imageUrl3?.toString();

      print('Image URL found: $imageUrl');
    } catch (e) {
      print('Error extracting image URL: $e');
    }

    if (imageUrl != null && imageUrl.isNotEmpty) {
      return Image.network(
        imageUrl,
        width: double.infinity,
        height: 250,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                  loadingProgress.expectedTotalBytes!
                  : null,
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          print('Image load error: $error');
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.broken_image, size: 80, color: Colors.grey.shade400),
                const SizedBox(height: 8),
                Text(
                  'Image not available',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
          );
        },
      );
    }

    // No image found
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image_not_supported, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 8),
          Text(
            'No image available',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}