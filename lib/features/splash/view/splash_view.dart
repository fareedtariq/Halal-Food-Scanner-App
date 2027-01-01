import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:halal_scanner/features/splash/controller/splash_controller.dart';
import '../../../utils/constants/design_tokens.dart';
import '../../../widgets/design/design_widgets.dart';

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    // Directly create instance here
    final controller = Get.put(SplashController());

    return Obx(
      () => Scaffold(
        backgroundColor: DesignTokens.forest,
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedOpacity(
                  opacity: controller.logoOpacity.value,
                  duration: const Duration(milliseconds: 800),
                  child: const DesignIcon(
                    'assets/design/icons/logo-large.svg',
                    size: 96,
                  ),
                ),
                const SizedBox(height: 20),
                AnimatedOpacity(
                  opacity: controller.titleOpacity.value,
                  duration: const Duration(milliseconds: 800),
                  child: Transform.translate(
                    offset: Offset(0, controller.titleOffset.value),
                    child: const Text(
                      'HalalScans',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                AnimatedOpacity(
                  opacity: controller.subtitleOpacity.value,
                  duration: const Duration(milliseconds: 800),
                  child: const Text(
                    'Check it before you eat it.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
