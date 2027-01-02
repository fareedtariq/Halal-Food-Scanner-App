import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../product/views/products_view.dart';
import '../../product/views/product_add_view.dart';
import '../../../services/product_lookup_service.dart';

class ScannerController extends GetxController {
  ScannerController({this.autoInitialize = true});

  final bool autoInitialize;
  final ProductLookupService _productLookupService = ProductLookupService();
  MobileScannerController? scannerController;

  var isProcessing = false.obs;
  var isTorchOn = false.obs;
  var isCameraInitialized = false.obs;
  var scannedBarcode = ''.obs;
  var initializationError = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoInitialize) initializeScanner();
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

  /// Fetch product data from Open Food Facts.
  Future<void> fetchProductData(String barcode) async {
    print('🌐 [ScannerController] Fetching product data for: $barcode');

    try {
      final result = await _productLookupService.lookup(barcode);

      switch (result.outcome) {
        case ProductLookupOutcome.found:
        case ProductLookupOutcome.incomplete:
          Get.to(
            () => ProductDetailScreen(
              barcode: barcode,
              initialProduct: result.product,
            ),
          );
          break;
        case ProductLookupOutcome.notFound:
          Get.off(() => ProductAddView(barcode: barcode));
          break;
        case ProductLookupOutcome.failure:
          Get.snackbar(
            'Lookup unavailable',
            result.errorMessage ??
                'Could not look up this product. Scan again to retry.',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
          );
          restartScanner();
          break;
      }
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
