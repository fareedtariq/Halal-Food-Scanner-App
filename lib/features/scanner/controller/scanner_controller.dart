import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../product/views/products_view.dart';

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

      // Give a small delay for initialization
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

    // Vibrate or provide feedback
    print('🔔 [ScannerController] Providing haptic feedback');

    // Show scanning feedback
    Get.snackbar(
      "Scanning...",
      "Barcode: $barcode",
      backgroundColor: Colors.blue,
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 2),
    );

    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Fetch product data (backend commented out)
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

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);

        if (data["product"] == null) {
          Get.snackbar(
            "Not Found",
            "This product is not available in OpenFoodFacts database.",
            backgroundColor: Colors.orange,
            colorText: Colors.white,
          );
        } else {
          print('✅ [ScannerController] Product found: ${data["product"]}');

          // Navigate by passing barcode only
          Get.to(() => ProductDetailScreen(barcode: barcode));
        }

      } else {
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
        "Error",
        "Failed to connect to API",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isProcessing.value = false;
    }
  }


  /// Toggle flash/torch
  void toggleTorch() {
    if (scannerController == null) {
      print('⚠️ [ScannerController] Scanner not initialized');
      return;
    }

    try {
      print('🔦 [ScannerController] Toggling torch');
      scannerController?.toggleTorch();
      isTorchOn.value = !isTorchOn.value;
      print('💡 [ScannerController] Torch is now: ${isTorchOn.value ? "ON" : "OFF"}');
    } catch (e) {
      print('❌ [ScannerController] Error toggling torch: $e');
    }
  }

  /// Stop scanner
  void stopScanner() {
    if (scannerController == null) {
      print('⚠️ [ScannerController] Scanner not initialized');
      return;
    }

    try {
      print('🛑 [ScannerController] Stopping scanner');
      scannerController?.stop();
    } catch (e) {
      print('❌ [ScannerController] Error stopping scanner: $e');
    }
  }

  /// Restart scanner
  void restartScanner() {
    if (scannerController == null) {
      print('⚠️ [ScannerController] Scanner not initialized, reinitializing...');
      initializeScanner();
      return;
    }

    try {
      print('🔄 [ScannerController] Restarting scanner');
      scannerController?.start();
      isProcessing.value = false;
    } catch (e) {
      print('❌ [ScannerController] Error restarting scanner: $e');
    }
  }

  @override
  void onClose() {
    print('🗑️ [ScannerController] onClose called - disposing scanner');
    try {
      scannerController?.dispose();
    } catch (e) {
      print('❌ [ScannerController] Error disposing scanner: $e');
    }
    super.onClose();
  }
}