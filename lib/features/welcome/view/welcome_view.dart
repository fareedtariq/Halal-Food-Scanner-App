import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:halal_scanner/features/welcome/controller/welcome_controller.dart';

class WelcomeView extends StatelessWidget {
  const WelcomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(WelcomeController()); // <-- initialize controller

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    const baseWidth = 440.0;
    const baseHeight = 956.0;

    double sw(double w) => w * screenWidth / baseWidth;
    double sh(double h) => h * screenHeight / baseHeight;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF8F9FA), Color(0xFFE8F5E9)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: sh(150),
              child: Image.asset(
                "assets/logo.jpg",
                fit: BoxFit.contain,
              ),
            ),
            SizedBox(height: sh(24)),
            Text(
              "HalalScans",
              style: TextStyle(
                fontFamily: "Poppins",
                fontWeight: FontWeight.bold,
                fontSize: sw(32),
                color: const Color(0xFF2E8B57),
              ),
            ),
            SizedBox(height: sh(8)),
            Text(
              "Scan Smart. Eat Halal.",
              style: TextStyle(
                fontFamily: "Montserrat",
                fontSize: sw(16),
                color: const Color(0xFF212121).withOpacity(0.7),
              ),
            ),
            SizedBox(height: sh(40)),

            // LOGIN BUTTON
            SizedBox(
              width: sw(280),
              height: sh(50),
              child: ElevatedButton(
                onPressed: controller.goToLogin, // use controller
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E8B57),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(sw(12)),
                  ),
                ),
                child: Text(
                  "Get Started",
                  style: TextStyle(
                    fontFamily: "Poppins",
                    fontWeight: FontWeight.bold,
                    fontSize: sw(18),
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
