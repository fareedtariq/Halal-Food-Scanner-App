import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/login_controller.dart';
import 'phone_number_field.dart';
import '../../../widgets/halal_lens_ui.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LoginController());

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    const baseWidth = 440.0;
    const baseHeight = 956.0;

    double sw(double w) => w * screenWidth / baseWidth;
    double sh(double h) => h * screenHeight / baseHeight;

    return Scaffold(
      backgroundColor: HalalLensColors.background,
      appBar: AppBar(
        title: Text(
          "HalalScans",
          style: TextStyle(
            fontFamily: "Plus Jakarta Sans",
            fontWeight: FontWeight.bold,
            fontSize: sw(20),
            color: HalalLensColors.textPrimary,
          ),
        ),
        centerTitle: true,
        backgroundColor: HalalLensColors.background,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: sw(24)),
            child: Obx(
              () => Column(
                children: [
                  SizedBox(height: sh(40)),

                  // Logo or Icon
                  Container(
                    width: sw(100),
                    height: sw(100),
                    decoration: BoxDecoration(
                      color: HalalLensColors.gold.withOpacity(0.18),
                      shape: BoxShape.circle,
                    ),
                    child: Image.asset(
                      "assets/logo.jpg",
                      width: sw(100),
                      height: sw(100),
                    ),
                  ),
                  SizedBox(height: sh(32)),

                  // Welcome Text
                  Text(
                    "Sign in to continue",
                    style: TextStyle(
                      fontFamily: "Plus Jakarta Sans",
                      fontWeight: FontWeight.bold,
                      fontSize: sw(24),
                      color: HalalLensColors.primary,
                    ),
                  ),
                  SizedBox(height: sh(12)),

                  // Subtitle
                  Text(
                    "Verify your phone number to get started",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: "Plus Jakarta Sans",
                      fontSize: sw(15),
                      color: HalalLensColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  SizedBox(height: sh(8)),

                  // Additional Info
                  Text(
                    "We'll send you a verification code",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: "Plus Jakarta Sans",
                      fontSize: sw(13),
                      color: HalalLensColors.textSecondary,
                    ),
                  ),
                  SizedBox(height: sh(48)),

                  // Phone Number Field with Country Code
                  Container(
                    decoration: BoxDecoration(
                      color: HalalLensColors.surface,
                      border: Border.all(
                        color: HalalLensColors.border,
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(sw(16)),
                      boxShadow: [
                        BoxShadow(
                          color: HalalLensColors.primary.withOpacity(0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: PhoneNumberField(
                      controller: controller.phoneController,
                      onInputChanged: controller.onPhoneNumberChanged,
                      scaleWidth: sw,
                      scaleHeight: sh,
                    ),
                  ),
                  SizedBox(height: sh(40)),

                  // Send OTP Button
                  Container(
                    width: double.infinity,
                    height: sh(56),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          HalalLensColors.primary,
                          HalalLensColors.darkGreen,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(sw(16)),
                      boxShadow: [
                        BoxShadow(
                          color: HalalLensColors.primary.withOpacity(0.2),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(sw(16)),
                        ),
                      ),
                      onPressed: controller.isLoading.value
                          ? null
                          : controller.sendOTP,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (controller.isLoading.value) ...[
                            SizedBox(
                              width: sw(18),
                              height: sw(18),
                              child: const CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            ),
                            SizedBox(width: sw(10)),
                          ] else ...[
                            Icon(
                              Icons.phone_android,
                              size: sw(22),
                              color: Colors.white,
                            ),
                            SizedBox(width: sw(8)),
                          ],
                          Text(
                            controller.isLoading.value
                                ? "Sending OTP..."
                                : "Send OTP",
                            style: TextStyle(
                              fontFamily: "Plus Jakarta Sans",
                              fontWeight: FontWeight.bold,
                              fontSize: sw(16),
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: sh(32)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
