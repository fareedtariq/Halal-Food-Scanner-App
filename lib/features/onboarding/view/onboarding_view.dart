import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:halal_scanner/features/onboarding/controller/onboarding_controller.dart';

class OnboardingView extends StatelessWidget {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OnboardingController());

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    const baseWidth = 440.0;
    const baseHeight = 956.0;

    double sw(double w) => w * screenWidth / baseWidth;
    double sh(double h) => h * screenHeight / baseHeight;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Obx(
            () => Column(
          children: [
            Expanded(
              child: PageView(
                controller: controller.pageController,
                onPageChanged: controller.onPageChanged,
                children: [
                  _buildPage(
                    sw,
                    sh,
                    imagePath: "assets/onboard1.svg",
                    title: "Scan Products",
                    subtitle: "Scan any food item instantly",
                  ),
                  _buildPage(
                    sw,
                    sh,
                    imagePath: "assets/onboard2.svg",
                    title: "Know What’s Inside",
                    subtitle: "Halal / Haram result based on ingredients",
                  ),
                  _buildPage(
                    sw,
                    sh,
                    imagePath: "assets/onboard3.svg",
                    title: "Eat With Confidence",
                    subtitle: "Your trusted halal companion",
                    isLast: true,
                  ),
                ],
              ),
            ),

            // DOTS
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                3,
                    (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: EdgeInsets.symmetric(
                      horizontal: sw(5), vertical: sh(20)),
                  width: controller.currentPage.value == index
                      ? sw(20)
                      : sw(8),
                  height: sw(8),
                  decoration: BoxDecoration(
                    color: controller.currentPage.value == index
                        ? const Color(0xFF2E8B57)
                        : Colors.grey[400],
                    borderRadius: BorderRadius.circular(sw(4)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(
      double Function(double) sw,
      double Function(double) sh, {
        required String imagePath,
        required String title,
        required String subtitle,
        bool isLast = false,
      }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sw(24)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: sh(300),
            child: SvgPicture.asset(
              imagePath,
              fit: BoxFit.contain,
            ),
          ),
          SizedBox(height: sh(40)),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: "Poppins",
              fontWeight: FontWeight.bold,
              fontSize: sw(28),
              color: const Color(0xFF212121),
            ),
          ),
          SizedBox(height: sh(16)),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: "Montserrat",
              fontSize: sw(16),
              color: const Color(0xFF212121).withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }
}
