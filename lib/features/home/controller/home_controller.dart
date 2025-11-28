import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../product/views/products_view.dart';
import '../../scanner/views/scanner_view.dart';


class HomeController extends GetxController {
  var selectedIndex = 0.obs;
  var location = 'Fetching location...'.obs;
  var isSearching = false.obs;
  var searchQuery = ''.obs;
  var isNotificationOpen = false.obs;
  var hasNotifications = true.obs;
  var isLoadingLocation = false.obs;

  final TextEditingController searchController = TextEditingController();

  // Dynamic recently scanned list
  var recentlyScanned = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    print('HomeController initialized');
    // Load products first before fetching location
    _initializeController();
  }

  /// Initialize controller and load data
  Future<void> _initializeController() async {
    // Load saved products first
    await loadRecentlyScanned();
    // Then fetch location
    fetchLocation();
  }

  @override
  void onReady() {
    super.onReady();
    print('HomeController ready. Products count: ${recentlyScanned.length}');
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  /// Load recently scanned products from SharedPreferences
  Future<void> loadRecentlyScanned() async {
    try {
      print('Loading recently scanned products...');
      final prefs = await SharedPreferences.getInstance();
      final String? savedProducts = prefs.getString('recently_scanned');

      if (savedProducts != null) {
        final List<dynamic> decoded = jsonDecode(savedProducts);
        recentlyScanned.value = List<Map<String, dynamic>>.from(
            decoded.map((item) => Map<String, dynamic>.from(item))
        );
        print('Loaded ${recentlyScanned.length} products from storage');
      } else {
        print('No saved products found');
      }
    } catch (e) {
      print('Error loading recently scanned: $e');
    }
  }

  /// Save recently scanned products to SharedPreferences
  Future<void> saveRecentlyScanned() async {
    try {
      print('=== SAVING RECENTLY SCANNED ===');
      print('Products to save: ${recentlyScanned.length}');

      final prefs = await SharedPreferences.getInstance();
      final String encoded = jsonEncode(recentlyScanned);

      print('Encoded data length: ${encoded.length} characters');

      final bool success = await prefs.setString('recently_scanned', encoded);

      if (success) {
        print('✅ Products saved successfully');

        // Verify by reading back
        final String? verification = prefs.getString('recently_scanned');
        if (verification != null) {
          print('✅ Verification successful - data exists in storage');
        } else {
          print('⚠️ Verification failed - data not found after save');
        }
      } else {
        print('❌ Save operation returned false');
      }

      print('=== SAVE COMPLETE ===');
    } catch (e, stackTrace) {
      print('❌ Error saving recently scanned: $e');
      print('Stack trace: $stackTrace');
    }
  }

  /// Add a new scanned product to the list
  void addScannedProduct(Map<String, dynamic> productData) {
    print('HomeController: Adding scanned product');
    print('Product name: ${productData['product_name']}');
    print('Current list size: ${recentlyScanned.length}');

    // Create product entry
    final newProduct = {
      'title': productData['product_name'] ?? 'Unknown Product',
      'subtitle': _getHalalStatus(productData),
      'price': productData['quantity'] ?? 'N/A',
      'icon': _getStatusIcon(productData),
      'color': _getStatusColor(productData),
      'barcode': productData['barcode'] ?? '',
      'image': productData['image_url'] ?? '',
      'timestamp': DateTime.now().toIso8601String(),
    };

    print('Created product entry: ${newProduct['title']}');

    // Check if product already exists (by barcode)
    final existingIndex = recentlyScanned.indexWhere(
            (p) => p['barcode'] == newProduct['barcode'] && newProduct['barcode'].isNotEmpty
    );

    if (existingIndex != -1) {
      print('Product exists at index $existingIndex, updating...');
      // Update existing product (move to top)
      recentlyScanned.removeAt(existingIndex);
    }

    // Add to the beginning of the list
    recentlyScanned.insert(0, newProduct);
    print('Product added. New list size: ${recentlyScanned.length}');

    // Keep only last 20 items
    if (recentlyScanned.length > 20) {
      recentlyScanned.removeRange(20, recentlyScanned.length);
      print('Trimmed list to 20 items');
    }

    // Save to local storage
    saveRecentlyScanned();

    // Show success message
    Get.snackbar(
      "Product Added",
      "${newProduct['title']} added to recently scanned",
      backgroundColor: Colors.green,
      colorText: Colors.white,
      icon: const Icon(Icons.check_circle, color: Colors.white),
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 2),
    );
  }

  /// Determine halal status from product data
  String _getHalalStatus(Map<String, dynamic> productData) {
    final labels = productData['labels']?.toString().toLowerCase() ?? '';
    final ingredients = productData['ingredients_text']?.toString().toLowerCase() ?? '';

    if (labels.contains('halal')) {
      return 'Certified Halal';
    } else if (labels.contains('vegan') || labels.contains('vegetarian')) {
      return 'Halal Certified';
    } else if (ingredients.contains('pork') ||
        ingredients.contains('alcohol') ||
        ingredients.contains('gelatin')) {
      return 'Not Verified';
    } else {
      return 'Pending Verification';
    }
  }

  /// Get status icon based on halal status
  IconData _getStatusIcon(Map<String, dynamic> productData) {
    final status = _getHalalStatus(productData);

    if (status.contains('Certified')) {
      return Icons.check_circle_rounded;
    } else if (status.contains('Pending')) {
      return Icons.pending_rounded;
    } else {
      return Icons.cancel_rounded;
    }
  }

  /// Get status color based on halal status
  Color _getStatusColor(Map<String, dynamic> productData) {
    final status = _getHalalStatus(productData);

    if (status.contains('Certified')) {
      return Colors.green;
    } else if (status.contains('Pending')) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  /// Clear all recently scanned products
  Future<void> clearRecentlyScanned() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('recently_scanned');
      recentlyScanned.clear();

      Get.snackbar(
        "Cleared",
        "Recently scanned history cleared",
        backgroundColor: Colors.grey,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    } catch (e) {
      print('Error clearing recently scanned: $e');
    }
  }

  /// Remove a specific product from recently scanned
  void removeScannedProduct(int index) {
    if (index >= 0 && index < recentlyScanned.length) {
      final product = recentlyScanned[index];
      recentlyScanned.removeAt(index);
      saveRecentlyScanned();

      Get.snackbar(
        "Removed",
        "${product['title']} removed from history",
        backgroundColor: Colors.grey,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        duration: const Duration(seconds: 2),
      );
    }
  }

  void toggleNotification() {
    isNotificationOpen.value = !isNotificationOpen.value;
  }

  void changeTab(int index) {
    selectedIndex.value = index;
    if (isSearching.value) {
      toggleSearch();
    }
  }

  void toggleSearch() {
    isSearching.value = !isSearching.value;
    if (!isSearching.value) {
      searchController.clear();
      searchQuery.value = '';
    }
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
  }

  /// Enhanced scan action with product detail navigation
  void scanAction() async {
    print('Scan action triggered');

    final result = await Get.to(() => const ScannerScreen());

    print('Scan result: $result');

    if (result != null && result.toString().isNotEmpty) {
      print("Scanned Barcode: $result");

      // Navigate to product detail screen and wait for it to close
      await Get.to(() => ProductDetailScreen(barcode: result.toString()));

      // Reload the recently scanned list when coming back
      print('Returned from product detail. Reloading list...');
      await loadRecentlyScanned();

      // Force UI update
      recentlyScanned.refresh();
      print('List reloaded. Count: ${recentlyScanned.length}');
    } else {
      print('No barcode scanned or cancelled');
    }
  }

  /// Navigate to product detail when clicking on recently scanned item
  void openProductDetail(String barcode) {
    if (barcode.isNotEmpty) {
      Get.to(() => ProductDetailScreen(barcode: barcode));
    }
  }

  /// Filter products based on search query
  List<Map<String, dynamic>> get filteredProducts {
    if (searchQuery.value.isEmpty) {
      return recentlyScanned;
    }
    return recentlyScanned.where((product) {
      final title = product['title'].toString().toLowerCase();
      final subtitle = product['subtitle'].toString().toLowerCase();
      final query = searchQuery.value.toLowerCase();

      return title.contains(query) || subtitle.contains(query);
    }).toList();
  }

  /// Real-time Location Fetching
  void fetchLocation() async {
    try {
      isLoadingLocation.value = true;
      location.value = 'Fetching location...';

      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        location.value = 'Enable location services';
        _showLocationServiceDialog();
        isLoadingLocation.value = false;
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          location.value = 'Location permission denied';
          _showPermissionDialog();
          isLoadingLocation.value = false;
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        location.value = 'Location permission denied';
        _showPermissionDeniedForeverDialog();
        isLoadingLocation.value = false;
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        String city = place.locality ?? place.subAdministrativeArea ?? '';
        String state = place.administrativeArea ?? '';

        if (city.isNotEmpty && state.isNotEmpty) {
          location.value = '$city, $state';
        } else if (city.isNotEmpty) {
          location.value = city;
        } else if (state.isNotEmpty) {
          location.value = state;
        } else {
          location.value = '${place.country ?? "Unknown Location"}';
        }
      } else {
        location.value = 'Location found';
      }

      isLoadingLocation.value = false;

      Get.snackbar(
        "Location Updated",
        "Current location: ${location.value}",
        backgroundColor: Colors.green,
        colorText: Colors.white,
        icon: const Icon(Icons.location_on, color: Colors.white),
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        duration: const Duration(seconds: 2),
      );

    } catch (e) {
      location.value = 'Unable to fetch location';
      isLoadingLocation.value = false;

      Get.snackbar(
        'Location Error',
        'Failed to get your location. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        icon: const Icon(Icons.error_outline, color: Colors.white),
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        duration: const Duration(seconds: 3),
      );

      print('Location Error: $e');
    }
  }

  void _showLocationServiceDialog() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: const [
            Icon(Icons.location_off, color: Colors.red),
            SizedBox(width: 10),
            Text('Location Services Disabled'),
          ],
        ),
        content: const Text(
          'Please enable location services to get your current location.',
          style: TextStyle(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Geolocator.openLocationSettings();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  void _showPermissionDialog() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: const [
            Icon(Icons.location_disabled, color: Colors.orange),
            SizedBox(width: 10),
            Text('Location Permission'),
          ],
        ),
        content: const Text(
          'This app needs location permission to show nearby halal products.',
          style: TextStyle(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              fetchLocation();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Grant Permission'),
          ),
        ],
      ),
    );
  }

  void _showPermissionDeniedForeverDialog() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: const [
            Icon(Icons.warning_rounded, color: Colors.red),
            SizedBox(width: 10),
            Text('Permission Required'),
          ],
        ),
        content: const Text(
          'Location permission is permanently denied. Please enable it from app settings.',
          style: TextStyle(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Geolocator.openAppSettings();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  void changeLocation() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Change Location',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Select how you want to set your location',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 24),

            Container(
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.my_location_rounded, color: Colors.green),
                ),
                title: const Text(
                  'Use Current Location',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  'Enable GPS to find nearby products',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Get.back();
                  fetchLocation();
                },
              ),
            ),

            const SizedBox(height: 12),

            Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.search_rounded, color: Colors.grey.shade700),
                ),
                title: const Text(
                  'Search Location',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  'Manually enter your location',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Get.back();
                  _showSearchLocationDialog();
                },
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _showSearchLocationDialog() {
    final TextEditingController locationSearchController = TextEditingController();

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Search Location'),
        content: TextField(
          controller: locationSearchController,
          decoration: InputDecoration(
            hintText: 'Enter city or address',
            prefixIcon: const Icon(Icons.search),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (locationSearchController.text.isNotEmpty) {
                location.value = locationSearchController.text;
                Get.back();
                Get.snackbar(
                  'Location Updated',
                  'Location set to: ${locationSearchController.text}',
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                  icon: const Icon(Icons.check_circle, color: Colors.white),
                  margin: const EdgeInsets.all(16),
                  borderRadius: 12,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Set Location'),
          ),
        ],
      ),
    );
  }
}