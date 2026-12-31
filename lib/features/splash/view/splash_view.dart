import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:halal_scanner/features/splash/controller/splash_controller.dart';

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    // Directly create instance here
    final controller = Get.put(SplashController());

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // Base reference (iPhone 16 Pro Max)
    const baseWidth = 440.0;
    const baseHeight = 956.0;

    double sw(double w) => w * screenWidth / baseWidth;
    double sh(double h) => h * screenHeight / baseHeight;

    return Obx(
          () => Scaffold(
        backgroundColor: const Color(0xFF2E8B57), // Primary Halal Green
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // LOGO
              AnimatedOpacity(
                opacity: controller.logoOpacity.value,
                duration: const Duration(milliseconds: 800),
                child: SizedBox(
                  height: sh(130),
                  width: sw(130),
                  child: Image.asset(
                    "assets/logo.jpg",
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              SizedBox(height: sh(20)),

              // APP NAME
              AnimatedOpacity(
                opacity: controller.titleOpacity.value,
                duration: const Duration(milliseconds: 800),
                child: Transform.translate(
                  offset: Offset(0, controller.titleOffset.value),
                  child: Text(
                    "HalalScans",
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontWeight: FontWeight.bold,
                      fontSize: sw(32),
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              SizedBox(height: sh(10)),

              // SUBTITLE
              AnimatedOpacity(
                opacity: controller.subtitleOpacity.value,
                duration: const Duration(milliseconds: 800),
                child: Text(
                  "Scan Smart. Eat Halal.",
                  style: TextStyle(
                    fontFamily: "Montserrat",
                    fontSize: sw(16),
                    color: Colors.white.withOpacity(0.85),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
