import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:halal_scanner/features/scanner/controller/scanner_controller.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  bool _hasShownDialog = false;
  bool _isNavigating = false;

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
  void _showScanStatusDialog(String status, {bool isSuccess = false, required String barcode}) {
    if (_hasShownDialog || _isNavigating) return;
    _hasShownDialog = true;

    // Stop scanning immediately
    final controller = Get.find<ScannerController>();
    controller.scannerController?.stop();

    print('🎯 [Dialog] Showing dialog - Success: $isSuccess, Barcode: $barcode');

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black87,
      builder: (context) => WillPopScope(
        onWillPop: () async => false,
        child: Dialog(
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
                                ? [Colors.green.shade400, Colors.green.shade600]
                                : [Colors.red.shade400, Colors.red.shade600],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: (isSuccess ? Colors.green : Colors.red)
                                  .withOpacity(0.4),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Icon(
                          isSuccess ? Icons.check_circle_outline : Icons.error_outline,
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
                    color: isSuccess ? Colors.green.shade700 : Colors.red.shade700,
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
                        Navigator.pop(context);
                        _hasShownDialog = false;
                        // Restart scanner
                        controller.scannerController?.start();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade600,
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
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: Colors.green.shade600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    // Handle success case with proper delay
    if (isSuccess) {
      print('✅ [Dialog] Success case - will navigate to: $barcode');
      // Show "Processing" for 1.5 seconds then navigate
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (!mounted) {
          print('❌ [Dialog] Not mounted, aborting navigation');
          return;
        }

        print('🚀 [Dialog] Closing dialog and navigating...');
        _isNavigating = true;

        // Close dialog first
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }

        // Small delay to ensure dialog is closed
        Future.delayed(const Duration(milliseconds: 100), () {
          print('📍 [Navigation] Calling onBarcodeDetected with: $barcode');

          // Reset processing state before navigation
          controller.isProcessing.value = false;

          // Navigate to product screen
          controller.onBarcodeDetected(barcode);

          // Reset flags after a delay
          Future.delayed(const Duration(seconds: 1), () {
            if (mounted) {
              setState(() {
                _hasShownDialog = false;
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
    final ScannerController controller = Get.put(ScannerController());

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          "Scan Barcode",
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 20,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.green.shade600,
                Colors.green.shade700,
                Colors.teal.shade600,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 20),
          color: Colors.white,
          onPressed: () {
            // Turn off flash before going back
            if (controller.isTorchOn.value) {
              controller.toggleTorch();
            }
            Navigator.pop(context);
          },
        ),
        actions: [
          Obx(() => IconButton(
            icon: Icon(
              controller.isTorchOn.value ? Icons.flash_on : Icons.flash_off,
              color: controller.isTorchOn.value ? Colors.yellow.shade300 : Colors.white,
              size: 20,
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
              child: Container(
                margin: const EdgeInsets.all(32),
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.grey.shade900,
                      Colors.grey.shade800,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.red.shade400, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.shade900.withOpacity(0.3),
                      blurRadius: 20,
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
                        gradient: LinearGradient(
                          colors: [
                            Colors.red.shade400.withOpacity(0.2),
                            Colors.red.shade600.withOpacity(0.2),
                          ],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.camera_alt_outlined,
                        size: 64,
                        color: Colors.red.shade400,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Camera Unavailable',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      controller.initializationError.value,
                      style: TextStyle(
                        color: Colors.grey.shade300,
                        fontSize: 15,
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
                        backgroundColor: Colors.green.shade600,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          print('⏳ [ScannerScreen] Camera not initialized yet, showing loading');
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.green.shade600.withOpacity(0.3),
                        Colors.green.shade400.withOpacity(0.2),
                      ],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: CircularProgressIndicator(
                    color: Colors.green.shade400,
                    strokeWidth: 3,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Initializing Camera',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Please wait...',
                  style: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 14,
                  ),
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
                if (_hasShownDialog || _isNavigating || controller.isProcessing.value) {
                  return;
                }

                final List<Barcode> barcodes = capture.barcodes;
                print('📸 [ScannerScreen] Barcode(s) detected: ${barcodes.length}');

                if (barcodes.isEmpty) {
                  _showScanStatusDialog(
                    'Unable to read barcode. Please ensure the barcode is clear, well-lit, and fully visible in the frame.',
                    isSuccess: false,
                    barcode: '',
                  );
                  return;
                }

                for (final barcode in barcodes) {
                  final String? code = barcode.rawValue;
                  if (code != null && code.isNotEmpty) {
                    print('🔍 [ScannerScreen] Valid barcode found: $code');

                    // Set processing state
                    controller.isProcessing.value = true;

                    // Add a small delay to make it feel more professional
                    Future.delayed(const Duration(milliseconds: 800), () {
                      if (mounted && !_hasShownDialog) {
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
                    _showScanStatusDialog(
                      'Invalid barcode format detected. Please try scanning again.',
                      isSuccess: false,
                      barcode: '',
                    );
                  }
                }
              },
            ),

            // Professional dark overlay
            Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 0.6,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.3),
                    Colors.black.withOpacity(0.7),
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
                    width: 320,
                    height: 180,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.shade600.withOpacity(0.3),
                          blurRadius: 40,
                          spreadRadius: 10,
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
                              color: Colors.green.shade400,
                              width: 3,
                            ),
                          ),
                        ),

                        // Animated scanning line
                        Obx(() => !controller.isProcessing.value && !_hasShownDialog
                            ? const _AnimatedScanLine()
                            : const SizedBox.shrink()),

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
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.green.shade300,
                                    Colors.green.shade500,
                                  ],
                                ),
                                borderRadius: BorderRadius.only(
                                  topLeft: isTop && isLeft ? const Radius.circular(20) : Radius.zero,
                                  topRight: isTop && !isLeft ? const Radius.circular(20) : Radius.zero,
                                  bottomLeft: !isTop && isLeft ? const Radius.circular(20) : Radius.zero,
                                  bottomRight: !isTop && !isLeft ? const Radius.circular(20) : Radius.zero,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.green.shade400.withOpacity(0.6),
                                    blurRadius: 10,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: CustomPaint(
                                painter: _CornerPainter(
                                  isTop: isTop,
                                  isLeft: isLeft,
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Status indicator
                  Obx(() => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: controller.isProcessing.value || _hasShownDialog
                            ? [Colors.blue.shade600, Colors.blue.shade700]
                            : [Colors.green.shade600, Colors.green.shade700],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: (controller.isProcessing.value || _hasShownDialog
                              ? Colors.blue
                              : Colors.green)
                              .withOpacity(0.4),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (controller.isProcessing.value || _hasShownDialog)
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        else
                          const Icon(
                            Icons.qr_code_scanner,
                            color: Colors.white,
                            size: 20,
                          ),
                        const SizedBox(width: 10),
                        Text(
                          controller.isProcessing.value || _hasShownDialog
                              ? "Scanning..."
                              : "Ready to Scan",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  )),
                ],
              ),
            ),

            // Top instruction
            Positioned(
              top: 120,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  margin: const EdgeInsets.symmetric(horizontal: 40),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.center_focus_strong,
                        color: Colors.green.shade300,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      const Flexible(
                        child: Text(
                          "Center barcode in frame",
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
              bottom: 100,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withOpacity(0.7),
                      Colors.black.withOpacity(0.5),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.1),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 20,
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
                            color: Colors.amber.shade700.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.tips_and_updates,
                            color: Colors.amber.shade400,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          "Scanning Tips",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _buildTipRow(Icons.wb_sunny_outlined, "Ensure good lighting"),
                    const SizedBox(height: 8),
                    _buildTipRow(Icons.camera_alt_outlined, "Hold phone steady"),
                    const SizedBox(height: 8),
                    _buildTipRow(Icons.straighten, "Keep barcode flat & clear"),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
      floatingActionButton: Obx(() => !controller.isProcessing.value && !_hasShownDialog
          ? Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.green.shade600.withOpacity(0.4),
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
            _hasShownDialog = false;
            _isNavigating = false;
            Get.snackbar(
              "Scanner Reset",
              "Ready to scan again",
              backgroundColor: Colors.green.shade700,
              colorText: Colors.white,
              snackPosition: SnackPosition.BOTTOM,
              duration: const Duration(seconds: 2),
              margin: const EdgeInsets.all(16),
              borderRadius: 12,
              icon: const Icon(Icons.check_circle, color: Colors.white),
            );
          },
          backgroundColor: Colors.green.shade600,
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
          : const SizedBox.shrink()),
    );
  }

  Widget _buildTipRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.green.shade300, size: 16),
        const SizedBox(width: 10),
        Text(
          text,
          style: TextStyle(
            color: Colors.grey.shade300,
            fontSize: 13,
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
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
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
        return Positioned(
          top: _animation.value * 160 + 10,
          left: 10,
          right: 10,
          child: Container(
            height: 3,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  Colors.green.shade300,
                  Colors.green.shade400,
                  Colors.green.shade300,
                  Colors.transparent,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.shade400,
                  blurRadius: 12,
                  spreadRadius: 2,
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

  _CornerPainter({required this.isTop, required this.isLeft});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path();

    if (isTop && isLeft) {
      path.moveTo(0, 25);
      path.lineTo(0, 0);
      path.lineTo(25, 0);
    } else if (isTop && !isLeft) {
      path.moveTo(size.width - 25, 0);
      path.lineTo(size.width, 0);
      path.lineTo(size.width, 25);
    } else if (!isTop && isLeft) {
      path.moveTo(0, size.height - 25);
      path.lineTo(0, size.height);
      path.lineTo(25, size.height);
    } else {
      path.moveTo(size.width - 25, size.height);
      path.lineTo(size.width, size.height);
      path.lineTo(size.width, size.height - 25);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}