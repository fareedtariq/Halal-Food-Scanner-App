import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

// --- 1. ADD THESE IMPORTS ---
import 'package:openfoodfacts/openfoodfacts.dart'; // Needed for Product model
import '../../home/controller/history_controller.dart';
import '../../product/views/products_view.dart';
import '../../product/views/product_add_view.dart';

class ScannerController extends GetxController {
  MobileScannerController? scannerController;

  var isProcessing = false.obs;
  var isTorchOn = false.obs;
  var isCameraInitialized = false.obs;
  var scannedBarcode = ''.obs;
  var initializationError = ''.obs;

  @override
  void onInit() {
    super.onInit();
    print('🚀 [ScannerController] onInit called');
    initializeScanner();
  }

  Future<void> initializeScanner() async {
    try {
      print('📷 [ScannerController] Initializing scanner...');

      scannerController = MobileScannerController(
        detectionSpeed: DetectionSpeed.normal,
        facing: CameraFacing.back,
        torchEnabled: false,
        returnImage: false,
      );

      print('⏳ [ScannerController] Waiting for camera to start...');
      await Future.delayed(const Duration(milliseconds: 500));

      isCameraInitialized.value = true;
      print('✅ [ScannerController] Scanner initialized successfully');

    } catch (error) {
      print('❌ [ScannerController] Scanner initialization error: $error');
      initializationError.value = error.toString();
      isCameraInitialized.value = false;

      Get.snackbar(
        "Camera Error",
        "Failed to initialize camera: $error",
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
    }
  }

  /// Handle barcode detection
  Future<void> onBarcodeDetected(String barcode) async {
    if (isProcessing.value) {
      print('⏸️ [ScannerController] Already processing, skipping...');
      return;
    }

    print('📊 [ScannerController] Barcode detected: $barcode');
    isProcessing.value = true;
    scannedBarcode.value = barcode;

    print('🔔 [ScannerController] Providing haptic feedback');
    await Future.delayed(const Duration(milliseconds: 500));

    await fetchProductData(barcode);
  }

  /// Fetch product data from backend
  Future<void> fetchProductData(String barcode) async {
    print('🌐 [ScannerController] Fetching product data for: $barcode');

    const String baseUrl = "https://world.openfoodfacts.org/api/v2/product/";

    try {
      print('📡 [ScannerController] API Request: $baseUrl$barcode.json');

      final response = await http.get(
        Uri.parse("$baseUrl$barcode.json"),
        headers: {
          "User-Agent": "HalalScanner/1.0 (your-email@example.com)",
        },
      );

      print('📥 [ScannerController] Response: ${response.statusCode}');

      // --- SCENARIO 1: Product Found ---
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);

        if (data["product"] == null || data["status"] == 0) {
          print('⚠️ [ScannerController] Product data is incomplete. Navigating to Add Screen.');
          Get.off(() => ProductAddView(barcode: barcode));
        } else {
          print('✅ [ScannerController] Product found: ${data["product"]["product_name"]}');

          // --- 2. SAVE TO HISTORY HERE ---
          try {
            // Convert the raw JSON to the 'Product' object needed by HistoryController
            final productForHistory = Product.fromJson(data['product']);

            // Put the controller (in case it's not created yet) and add the item
            Get.put(HistoryController()).addToHistory(productForHistory);
            print("💾 [ScannerController] Saved to history successfully");
          } catch (e) {
            print("⚠️ [ScannerController] Failed to save history: $e");
          }
          // -------------------------------

          Get.to(() => ProductDetailScreen(barcode: barcode));
        }
      }

      // --- SCENARIO 2: Product Not Found (404) ---
      else if (response.statusCode == 404) {
        print('❌ [ScannerController] Product not found (404). Navigating to Add Screen.');
        Get.off(() => ProductAddView(barcode: barcode));
      }

      // --- SCENARIO 3: Actual Server Error ---
      else {
        print('❌ [ScannerController] Server Error: ${response.statusCode}');
        Get.snackbar(
          "Error",
          "Server returned error ${response.statusCode}",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      print('❌ [ScannerController] API Error: $e');

      Get.snackbar(
        "Connection Error",
        "Failed to connect to API",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isProcessing.value = false;
    }
  }

  void toggleTorch() {
    if (scannerController == null) return;
    try {
      scannerController?.toggleTorch();
      isTorchOn.value = !isTorchOn.value;
    } catch (e) {
      print('❌ Error toggling torch: $e');
    }
  }

  void stopScanner() {
    if (scannerController == null) return;
    try {
      scannerController?.stop();
    } catch (e) {
      print('❌ Error stopping scanner: $e');
    }
  }

  void restartScanner() {
    if (scannerController == null) {
      initializeScanner();
      return;
    }
    try {
      scannerController?.start();
      isProcessing.value = false;
    } catch (e) {
      print('❌ Error restarting scanner: $e');
    }
  }

  @override
  void onClose() {
    scannerController?.dispose();
    super.onClose();
  }
}