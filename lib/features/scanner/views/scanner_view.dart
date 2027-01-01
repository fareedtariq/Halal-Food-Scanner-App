import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../utils/constants/design_tokens.dart';
import '../../../widgets/design/design_widgets.dart';
import '../../home/views/search_view.dart';
import '../controller/scanner_controller.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key, this.controller, this.cameraPreview});

  final ScannerController? controller;
  final Widget? cameraPreview;

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  late final ScannerController _controller =
      widget.controller ?? Get.put(ScannerController());

  @override
  void dispose() {
    _controller.scannerController?.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: DesignTokens.scannerBackground,
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 17, 20, 3),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Back',
                  onPressed: () => Get.back(),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 32,
                    height: 36,
                  ),
                  icon: const DesignIcon(
                    'assets/design/icons/back.svg',
                    size: 20,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Scan barcode',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(child: _cameraPreview()),
                Transform.translate(
                  offset: const Offset(0, -16),
                  child: SizedBox(
                    width: 300,
                    height: 200,
                    child: Semantics(
                      image: true,
                      label: 'Camera scanning frame',
                      child: DesignIcon(
                        'assets/design/icons/scan-frame.svg',
                        size: 300,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 160,
                  child: Obx(
                    () => Text(
                      _controller.initializationError.value.isNotEmpty
                          ? 'Camera unavailable. Check camera access and retry.'
                          : 'Hold the barcode inside the frame',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton(
                    onPressed: _controller.toggleTorch,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFF51605B)),
                      shape: const StadiumBorder(),
                    ),
                    child: Obx(
                      () => Text(
                        _controller.isTorchOn.value
                            ? 'Turn off flash'
                            : 'Turn on flash',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DesignPrimaryButton(
                  label: 'Search by name instead',
                  onPressed: () => Get.to(() => const SearchScreen()),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _cameraPreview() {
    if (widget.cameraPreview != null) return widget.cameraPreview!;
    return Obx(() {
      if (_controller.initializationError.value.isNotEmpty) {
        return Center(
          child: TextButton(
            onPressed: _controller.initializeScanner,
            child: const Text(
              'Retry camera',
              style: TextStyle(color: Colors.white),
            ),
          ),
        );
      }

      final scanner = _controller.scannerController;
      if (!_controller.isCameraInitialized.value || scanner == null) {
        return const Center(
          child: CircularProgressIndicator(color: DesignTokens.gold),
        );
      }

      return MobileScanner(
        controller: scanner,
        onDetect: (capture) {
          for (final barcode in capture.barcodes) {
            final value = barcode.rawValue;
            if (value != null && value.isNotEmpty) {
              _controller.onBarcodeDetected(value);
              break;
            }
          }
        },
      );
    });
  }
}
