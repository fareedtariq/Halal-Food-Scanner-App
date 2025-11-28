import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:halal_scanner/features/scanner/controller/scanner_controller.dart';

class ScannerScreen extends StatelessWidget {
  const ScannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    print('🎨 [ScannerScreen] Building scanner screen');
    final ScannerController controller = Get.put(ScannerController());

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Scan Product Barcode"),
        backgroundColor: Colors.green.shade700,
        elevation: 0,
        actions: [
          Obx(() => IconButton(
            icon: Icon(
              controller.isTorchOn.value ? Icons.flash_on : Icons.flash_off,
              color: controller.isTorchOn.value ? Colors.yellow : Colors.white,
            ),
            onPressed: () {
              print('👆 [ScannerScreen] Torch button pressed');
              controller.toggleTorch();
            },
            tooltip: 'Toggle Flashlight',
          )),
        ],
      ),
      body: Obx(() {
        // Show loading or error state
        if (!controller.isCameraInitialized.value) {
          if (controller.initializationError.value.isNotEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text(
                    'Camera Initialization Failed',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      controller.initializationError.value,
                      style: const TextStyle(color: Colors.white70),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      print('🔄 [ScannerScreen] Retry initialization');
                      controller.initializeScanner();
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          print('⏳ [ScannerScreen] Camera not initialized yet, showing loading');
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                CircularProgressIndicator(color: Colors.green),
                SizedBox(height: 16),
                Text(
                  'Initializing Camera...',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ],
            ),
          );
        }

        if (controller.scannerController == null) {
          print('⚠️ [ScannerScreen] Scanner controller is null');
          return const Center(
            child: Text(
              'Scanner not available',
              style: TextStyle(color: Colors.white),
            ),
          );
        }

        print('📹 [ScannerScreen] Rendering MobileScanner');
        return Stack(
          children: [
            // Camera Scanner
            MobileScanner(
              controller: controller.scannerController!,
              onDetect: (capture) {
                final List<Barcode> barcodes = capture.barcodes;
                print('📸 [ScannerScreen] Barcode(s) detected: ${barcodes.length}');

                for (final barcode in barcodes) {
                  final String? code = barcode.rawValue;
                  if (code != null && code.isNotEmpty) {
                    print('🔍 [ScannerScreen] Valid barcode found: $code');
                    controller.onBarcodeDetected(code);
                    break; // Process only first valid barcode
                  }
                }
              },
            ),

            // Dark overlay with transparent center
            ColorFiltered(
              colorFilter: ColorFilter.mode(
                Colors.black.withOpacity(0.5),
                BlendMode.srcOut,
              ),
              child: Stack(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.transparent,
                      backgroundBlendMode: BlendMode.dstOut,
                    ),
                  ),
                  Center(
                    child: Container(
                      height: 250,
                      width: 250,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Scan frame border
            Center(
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.green, width: 3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Stack(
                  children: [
                    // Corner decorations
                    Positioned(
                      top: 0,
                      left: 0,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(color: Colors.green, width: 5),
                            left: BorderSide(color: Colors.green, width: 5),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(color: Colors.green, width: 5),
                            right: BorderSide(color: Colors.green, width: 5),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Colors.green, width: 5),
                            left: BorderSide(color: Colors.green, width: 5),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Colors.green, width: 5),
                            right: BorderSide(color: Colors.green, width: 5),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Instructions and status
            Positioned(
              bottom: 100,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  Obx(() => controller.isProcessing.value
                      ? Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          "Processing...",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  )
                      : Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Text(
                      "Align barcode within frame",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  ),
                  const SizedBox(height: 16),
                  Obx(() => controller.scannedBarcode.value.isNotEmpty
                      ? Text(
                    "Last scanned: ${controller.scannedBarcode.value}",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  )
                      : const SizedBox.shrink()),
                ],
              ),
            ),
          ],
        );
      }),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'restart',
            onPressed: () {
              print('🔄 [ScannerScreen] Restart button pressed');
              controller.restartScanner();
              Get.snackbar(
                "Scanner Reset",
                "Ready to scan again",
                backgroundColor: Colors.blue,
                colorText: Colors.white,
                snackPosition: SnackPosition.BOTTOM,
                duration: const Duration(seconds: 1),
              );
            },
            backgroundColor: Colors.blue,
            child: const Icon(Icons.refresh),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: 'torch',
            onPressed: () {
              print('🔦 [ScannerScreen] FAB Torch button pressed');
              controller.toggleTorch();
            },
            backgroundColor: Colors.green,
            child: Obx(() => Icon(
              controller.isTorchOn.value ? Icons.flash_on : Icons.flash_off,
            )),
          ),
        ],
      ),
    );
  }
}