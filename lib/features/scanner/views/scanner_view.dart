import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:halal_scanner/features/scanner/controller/scanner_controller.dart';
import '../../../widgets/halal_lens_ui.dart';

// --- ScannerScreen is now a StatelessWidget, letting GetX handle state more cleanly ---
class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  // Use a global key to track if a dialog is currently shown across navigations
  final GlobalKey<State> _dialogKey = GlobalKey<State>();
  bool _isNavigating = false;

  // Flag to check if a scan has been processed and is awaiting navigation
  bool _isScanProcessed = false;

  @override
  void dispose() {
    // Turn off flash when leaving scanner
    final controller = Get.find<ScannerController>();
    if (controller.isTorchOn.value) {
      controller.toggleTorch();
    }
    // Stop the scanner
    controller.scannerController?.stop();
    super.dispose();
  }

  // Show scan status dialog (prevents multiple dialogs)
  void _showScanStatusDialog(
    String status, {
    bool isSuccess = false,
    required String barcode,
  }) {
    // Use the controller's processing state as the primary guard
    final controller = Get.find<ScannerController>();
    if (_isNavigating || _isScanProcessed) return;

    _isScanProcessed = true; // Mark as processed for the current scan event

    // Stop scanning immediately and ensure flash is off if it was on
    controller.scannerController?.stop();
    if (controller.isTorchOn.value) {
      controller.toggleTorch();
    }

    print(
      '🎯 [Dialog] Showing dialog - Success: $isSuccess, Barcode: $barcode',
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black87,
      routeSettings: RouteSettings(name: 'ScanDialog'),
      builder: (context) {
        // Use the key here to track the dialog state
        return WillPopScope(
          onWillPop: () async => false,
          child: Dialog(
            key: _dialogKey,
            backgroundColor: Colors.transparent,
            elevation: 0,
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 30,
                    offset: const Offset(0, 15),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icon with animation
                  TweenAnimationBuilder(
                    tween: Tween<double>(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.elasticOut,
                    builder: (context, double value, child) {
                      return Transform.scale(
                        scale: value,
                        child: Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isSuccess
                                  ? [
                                      HalalLensColors.success,
                                      HalalLensColors.primary,
                                    ]
                                  : [
                                      HalalLensColors.error,
                                      HalalLensColors.error,
                                    ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color:
                                    (isSuccess
                                            ? HalalLensColors.success
                                            : HalalLensColors.error)
                                        .withOpacity(0.4),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Icon(
                            isSuccess
                                ? Icons.check_circle_outline
                                : Icons.error_outline,
                            color: Colors.white,
                            size: 50,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  Text(
                    isSuccess ? 'Barcode Detected!' : 'Scan Failed',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: isSuccess
                          ? HalalLensColors.darkGreen
                          : HalalLensColors.error,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    status,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey.shade700,
                      height: 1.5,
                    ),
                  ),
                  if (!isSuccess) ...[
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          // Close the dialog
                          Navigator.pop(context);
                          // Reset flags and restart scanner
                          _isScanProcessed = false;
                          controller.restartScanner();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: HalalLensColors.error,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Try Again',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 20),
                    Text(
                      'Processing...',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: 40,
                      height: 40,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: HalalLensColors.success,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );

    // Handle success case with proper delay and navigation
    if (isSuccess) {
      print('✅ [Dialog] Success case - will navigate to: $barcode');
      // Show "Processing" for 1.5 seconds then navigate
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (!mounted || _isNavigating) {
          print('❌ [Dialog] Not mounted or already navigating, aborting...');
          return;
        }

        print('🚀 [Dialog] Closing dialog and navigating...');
        _isNavigating = true;

        // Close dialog first
        // Check if the dialog is still open using its key or Navigator.canPop check for its route
        if (Navigator.canPop(context)) {
          // You might need a more precise check if other routes are open,
          // but for a clean app, this usually works.
          Navigator.pop(context);
        }

        // Small delay to ensure dialog is closed before navigation
        Future.delayed(const Duration(milliseconds: 100), () {
          print('📍 [Navigation] Calling onBarcodeDetected with: $barcode');

          // Navigate to product screen
          controller.onBarcodeDetected(barcode);

          // Reset flags after a small delay to prevent immediate re-scan on return
          // Note: The controller's isProcessing will be set to false *after* navigation
          Future.delayed(const Duration(seconds: 1), () {
            if (mounted) {
              setState(() {
                _isScanProcessed = false;
                _isNavigating = false;
              });
              print('🔄 [Navigation] Flags reset');
            }
          });
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    print('🎨 [ScannerScreen] Building scanner screen');
    // Ensure the controller is available
    final ScannerController controller = Get.put(ScannerController());

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        toolbarHeight: 68,
        titleSpacing: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Scan barcode',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 18,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Center the barcode in the frame',
              style: TextStyle(
                color: Color(0xFFD8E9DE),
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                HalalLensColors.darkGreen.withOpacity(0.82),
                Colors.black.withOpacity(0.12),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, size: 24),
          color: Colors.white,
          tooltip: 'Close scanner',
          onPressed: () {
            if (controller.isTorchOn.value) {
              controller.toggleTorch();
            }
            Navigator.pop(context);
          },
        ),
        actions: [
          Obx(
            () => IconButton(
              icon: Icon(
                controller.isTorchOn.value
                    ? Icons.flash_on_rounded
                    : Icons.flash_off_rounded,
                color: controller.isTorchOn.value
                    ? HalalLensColors.gold
                    : Colors.white,
                size: 23,
              ),
              onPressed: () {
                print('👆 [ScannerScreen] Torch button pressed');
                controller.toggleTorch();
              },
              tooltip: controller.isTorchOn.value
                  ? 'Turn flashlight off'
                  : 'Turn flashlight on',
            ),
          ),
        ],
      ),
      body: Obx(() {
        // --- Initialization and Error States (Improved Look) ---
        if (!controller.isCameraInitialized.value) {
          if (controller.initializationError.value.isNotEmpty) {
            final permissionRequired = controller.initializationError.value
                .toLowerCase()
                .contains('permission');
            return Center(
              child: Container(
                margin: const EdgeInsets.all(24),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: HalalLensColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF4ED),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        permissionRequired
                            ? Icons.no_photography_outlined
                            : Icons.camera_alt_outlined,
                        size: 54,
                        color: HalalLensColors.primary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      permissionRequired
                          ? 'Camera access needed'
                          : 'Camera unavailable',
                      style: TextStyle(
                        color: HalalLensColors.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      permissionRequired
                          ? 'Allow camera access in your device settings, then try again.'
                          : controller.initializationError.value,
                      style: const TextStyle(
                        color: HalalLensColors.textSecondary,
                        fontSize: 14,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 28),
                    ElevatedButton.icon(
                      onPressed: () {
                        print('🔄 [ScannerScreen] Retry initialization');
                        controller.initializeScanner();
                      },
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      label: const Text(
                        'Retry',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: HalalLensColors.primary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 5,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          print(
            '⏳ [ScannerScreen] Camera not initialized yet, showing loading',
          );
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: HalalLensColors.primary.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: CircularProgressIndicator(
                    color: HalalLensColors.gold,
                    strokeWidth: 3,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Initializing Camera',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          );
        }
        // --- End Initialization/Error States ---

        if (controller.scannerController == null) {
          print('⚠️ [ScannerScreen] Scanner controller is null');
          return const Center(
            child: Text(
              'Scanner not available',
              style: TextStyle(color: Colors.white, fontSize: 16),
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
                // Prevent multiple scans
                if (_isScanProcessed || _isNavigating) {
                  return;
                }

                final List<Barcode> barcodes = capture.barcodes;
                print(
                  '📸 [ScannerScreen] Barcode(s) detected: ${barcodes.length}',
                );

                if (barcodes.isEmpty) {
                  // Only show error dialog if not processing/navigating
                  if (!_isScanProcessed) {
                    _showScanStatusDialog(
                      'Unable to read barcode. Please ensure the barcode is clear, well-lit, and fully visible in the frame.',
                      isSuccess: false,
                      barcode: '',
                    );
                  }
                  return;
                }

                for (final barcode in barcodes) {
                  final String? code = barcode.rawValue;
                  if (code != null && code.isNotEmpty) {
                    print('🔍 [ScannerScreen] Valid barcode found: $code');

                    // Add a small delay for better user experience before showing dialog
                    Future.delayed(const Duration(milliseconds: 300), () {
                      if (mounted && !_isScanProcessed) {
                        // Show processing dialog
                        _showScanStatusDialog(
                          'Fetching product information...',
                          isSuccess: true,
                          barcode: code,
                        );
                      }
                    });
                    break;
                  } else {
                    if (!_isScanProcessed) {
                      _showScanStatusDialog(
                        'Invalid barcode format detected. Please try scanning again.',
                        isSuccess: false,
                        barcode: '',
                      );
                    }
                  }
                }
              },
            ),

            // Professional dark overlay
            Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 0.7,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.2),
                    Colors.black.withOpacity(0.5),
                  ],
                ),
              ),
            ),

            // Scanning frame with professional design
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Professional Barcode Frame
                  Container(
                    width:
                        MediaQuery.of(context).size.width *
                        0.8, // Dynamic width
                    height: 180,
                    constraints: const BoxConstraints(maxWidth: 400),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: HalalLensColors.gold.withOpacity(0.4),
                          blurRadius: 40,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        // Main border
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: HalalLensColors.gold.withOpacity(0.8),
                              width: 2,
                            ),
                          ),
                        ),

                        // Animated scanning line
                        // Only show if not actively processing or already navigated
                        !_isScanProcessed && !_isNavigating
                            ? const _AnimatedScanLine()
                            : const SizedBox.shrink(),

                        // Professional corner markers
                        ...List.generate(4, (index) {
                          final isTop = index < 2;
                          final isLeft = index % 2 == 0;
                          return Positioned(
                            top: isTop ? -3 : null,
                            bottom: !isTop ? -3 : null,
                            left: isLeft ? -3 : null,
                            right: !isLeft ? -3 : null,
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.only(
                                  topLeft: isTop && isLeft
                                      ? const Radius.circular(20)
                                      : Radius.zero,
                                  topRight: isTop && !isLeft
                                      ? const Radius.circular(20)
                                      : Radius.zero,
                                  bottomLeft: !isTop && isLeft
                                      ? const Radius.circular(20)
                                      : Radius.zero,
                                  bottomRight: !isTop && !isLeft
                                      ? const Radius.circular(20)
                                      : Radius.zero,
                                ),
                              ),
                              child: CustomPaint(
                                painter: _CornerPainter(
                                  isTop: isTop,
                                  isLeft: isLeft,
                                  color: HalalLensColors.gold,
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Status indicator
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: _isScanProcessed || _isNavigating
                            ? [
                                HalalLensColors.primary,
                                HalalLensColors.darkGreen,
                              ]
                            : [
                                HalalLensColors.primary,
                                HalalLensColors.darkGreen,
                              ],
                      ),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color:
                              (_isScanProcessed || _isNavigating
                                      ? HalalLensColors.primary
                                      : HalalLensColors.gold)
                                  .withOpacity(0.4),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_isScanProcessed || _isNavigating)
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        else
                          const Icon(
                            Icons.qr_code_scanner,
                            color: Colors.white,
                            size: 22,
                          ),
                        const SizedBox(width: 12),
                        Text(
                          _isScanProcessed || _isNavigating
                              ? "Processing Scan..."
                              : "Ready to Scan",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Top instruction
            Positioned(
              top: 100, // Adjusted position for AppBar height
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  margin: const EdgeInsets.symmetric(horizontal: 40),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: HalalLensColors.gold.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.center_focus_strong,
                        color: HalalLensColors.gold,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      const Flexible(
                        child: Text(
                          "Align barcode horizontally within the frame",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom tips card
            Positioned(
              bottom: 40,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.grey.shade900.withOpacity(0.9),
                      Colors.grey.shade800.withOpacity(0.7),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: HalalLensColors.gold.withOpacity(0.2),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.4),
                      blurRadius: 25,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: HalalLensColors.primary.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.lightbulb_outline,
                            color: HalalLensColors.gold,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          "Optimizing Scan",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 20, color: Colors.white12),
                    _buildTipRow(
                      Icons.brightness_5,
                      "Ensure good lighting for clear contrast",
                    ),
                    const SizedBox(height: 8),
                    _buildTipRow(
                      Icons.camera_enhance,
                      "Keep your phone perfectly steady",
                    ),
                    const SizedBox(height: 8),
                    _buildTipRow(
                      Icons.zoom_out_map,
                      "Maintain a proper distance (4-8 inches)",
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
      // Floating button to manually reset the scanner state
      floatingActionButton:
          (!_isScanProcessed &&
              !_isNavigating &&
              controller.isCameraInitialized.value)
          ? Container(
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: HalalLensColors.primary.withOpacity(0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: FloatingActionButton.extended(
                heroTag: 'restart',
                onPressed: () {
                  print('🔄 [ScannerScreen] Restart button pressed');
                  controller.restartScanner();
                  setState(() {
                    _isScanProcessed = false;
                    _isNavigating = false;
                  });
                  // Removed Snackbar: No feedback required on manual reset
                },
                backgroundColor: HalalLensColors.primary,
                elevation: 0,
                icon: const Icon(Icons.refresh, color: Colors.white, size: 22),
                label: const Text(
                  'Reset Scanner',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
            )
          : const SizedBox.shrink(),
    );
  }

  Widget _buildTipRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: HalalLensColors.gold, size: 18),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            text,
            style: TextStyle(color: Colors.grey.shade300, fontSize: 14),
          ),
        ),
      ],
    );
  }
}

// Animated Scanning Line Widget
class _AnimatedScanLine extends StatefulWidget {
  const _AnimatedScanLine();

  @override
  State<_AnimatedScanLine> createState() => _AnimatedScanLineState();
}

class _AnimatedScanLineState extends State<_AnimatedScanLine>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(
        milliseconds: 2500,
      ), // Slower, more deliberate speed
      vsync: this,
    )..repeat(reverse: true);

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutSine, // Smoother curve
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        // Line moves from top (0) to bottom (1)
        final height = 180.0;
        final margin = 10.0;
        return Positioned(
          top: _animation.value * (height - 3) + margin, // 3 is the line height
          left: margin,
          right: margin,
          child: Container(
            height: 3,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  HalalLensColors.gold.withOpacity(0.8),
                  HalalLensColors.gold,
                  HalalLensColors.gold.withOpacity(0.8),
                  Colors.transparent,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: HalalLensColors.gold,
                  blurRadius: 15,
                  spreadRadius: 3,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// Custom painter for corner decorations
class _CornerPainter extends CustomPainter {
  final bool isTop;
  final bool isLeft;
  final Color color;

  _CornerPainter({
    required this.isTop,
    required this.isLeft,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color =
          color // Use the provided color
      ..strokeWidth =
          4 // Thicker, more prominent corner
      ..strokeCap = StrokeCap
          .square // Squared ends
      ..style = PaintingStyle.stroke;

    final length =
        size.width * 0.5; // Corner length is 50% of the box size (20 units)
    final path = Path();

    if (isTop && isLeft) {
      // Top-Left corner
      path.moveTo(0, length);
      path.lineTo(0, 0);
      path.lineTo(length, 0);
    } else if (isTop && !isLeft) {
      // Top-Right corner
      path.moveTo(size.width - length, 0);
      path.lineTo(size.width, 0);
      path.lineTo(size.width, length);
    } else if (!isTop && isLeft) {
      // Bottom-Left corner
      path.moveTo(0, size.height - length);
      path.lineTo(0, size.height);
      path.lineTo(length, size.height);
    } else {
      // Bottom-Right corner
      path.moveTo(size.width - length, size.height);
      path.lineTo(size.width, size.height);
      path.lineTo(size.width, size.height - length);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
