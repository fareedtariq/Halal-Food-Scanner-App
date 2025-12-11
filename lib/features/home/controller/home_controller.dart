import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../product/views/products_view.dart';
import '../../scanner/views/scanner_view.dart';

class HomeController extends GetxController {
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
    _initializeController();
  }

  Future<void> _initializeController() async {
    await loadRecentlyScanned();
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

  // --- 1. LOAD DATA ---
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

  // --- 2. SAVE DATA (FIXED) ---
  Future<void> saveRecentlyScanned() async {
    try {
      print('=== SAVING RECENTLY SCANNED ===');
      final prefs = await SharedPreferences.getInstance();

      // Now safe because we only store Strings/Numbers/Booleans
      final String encoded = jsonEncode(recentlyScanned);

      final bool success = await prefs.setString('recently_scanned', encoded);

      if (success) {
        print('✅ Products saved successfully');
      } else {
        print('❌ Save operation returned false');
      }
    } catch (e, stackTrace) {
      print('❌ Error saving recently scanned: $e');
      print('Stack trace: $stackTrace');
    }
  }

  // --- 3. ADD PRODUCT (FIXED: No Icons/Colors) ---
  void addScannedProduct(Map<String, dynamic> productData) {
    print('HomeController: Adding scanned product: ${productData['product_name']}');

    // ⚠️ CRITICAL FIX: We do NOT store Icons or Colors directly.
    // We store the status TEXT. The UI will generate the Icon/Color based on this text.
    final newProduct = {
      'title': productData['product_name'] ?? 'Unknown Product',
      'subtitle': _getHalalStatus(productData), // Storing status as TEXT
      'price': productData['quantity'] ?? 'N/A',
      // 'icon': REMOVED - Causes Crash
      // 'color': REMOVED - Causes Crash
      'barcode': productData['barcode'] ?? '',
      'image': productData['image_url'] ?? '',
      'timestamp': DateTime.now().toIso8601String(),
    };

    final existingIndex = recentlyScanned.indexWhere(
            (p) => p['barcode'] == newProduct['barcode'] && newProduct['barcode'].toString().isNotEmpty
    );

    if (existingIndex != -1) {
      recentlyScanned.removeAt(existingIndex);
    }

    recentlyScanned.insert(0, newProduct);

    if (recentlyScanned.length > 20) {
      recentlyScanned.removeRange(20, recentlyScanned.length);
    }

    saveRecentlyScanned();

    Get.snackbar(
      "Product Added",
      "${newProduct['title']} added to recently scanned",
      backgroundColor: Colors.green,
      colorText: Colors.white,
      icon: const Icon(Icons.check_circle, color: Colors.white),
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 2),
    );
  }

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

  // --- 4. UI HELPERS (Use these in your View) ---
  // Call these methods in your UI passing the saved 'subtitle' string

  IconData getStatusIcon(String status) {
    if (status.contains('Certified')) return Icons.check_circle_rounded;
    if (status.contains('Pending')) return Icons.pending_rounded;
    return Icons.cancel_rounded;
  }

  Color getStatusColor(String status) {
    if (status.contains('Certified')) return Colors.green;
    if (status.contains('Pending')) return Colors.orange;
    return Colors.red;
  }

  // --- 5. OTHER METHODS ---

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
        duration: const Duration(seconds: 2),
      );
    }
  }

  void toggleNotification() {
    isNotificationOpen.value = !isNotificationOpen.value;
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

  void scanAction() async {
    print('Scan action triggered');
    final result = await Get.to(() => const ScannerScreen());

    if (result != null && result.toString().isNotEmpty) {
      await Get.to(() => ProductDetailScreen(barcode: result.toString()));
      await loadRecentlyScanned();
      recentlyScanned.refresh();
    }
  }

  void openProductDetail(String barcode) {
    if (barcode.isNotEmpty) {
      Get.to(() => ProductDetailScreen(barcode: barcode));
    }
  }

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

      // Removed initial snackbar to avoid spamming on start

    } catch (e) {
      location.value = 'Unable to fetch location';
      isLoadingLocation.value = false;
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
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Set Location'),
          ),
        ],
      ),
    );
  }
}