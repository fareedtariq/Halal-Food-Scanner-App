import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import '../controller/login_controller.dart';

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
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          "Halal Lens",
          style: TextStyle(
            fontFamily: "Poppins",
            fontWeight: FontWeight.bold,
            fontSize: sw(20),
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF2E8B57),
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
                      color: const Color(0xFF2E8B57).withOpacity(0.1),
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
                    "Welcome",
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontWeight: FontWeight.bold,
                      fontSize: sw(36),
                      color: const Color(0xFF2E8B57),
                    ),
                  ),
                  SizedBox(height: sh(12)),

                  // Subtitle
                  Text(
                    "Verify your phone number to get started",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: "Montserrat",
                      fontSize: sw(15),
                      color: const Color(0xFF757575),
                      height: 1.5,
                    ),
                  ),
                  SizedBox(height: sh(8)),

                  // Additional Info
                  Text(
                    "We'll send you a verification code",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: "Montserrat",
                      fontSize: sw(13),
                      color: const Color(0xFF9E9E9E),
                    ),
                  ),
                  SizedBox(height: sh(48)),

                  // Phone Number Field with Country Code
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      border: Border.all(
                        color: const Color(0xFFE0E0E0),
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(sw(16)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF2E8B57).withOpacity(0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Country Code Selector
                        InkWell(
                          onTap: controller.showCountryCodePicker,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(sw(16)),
                            bottomLeft: Radius.circular(sw(16)),
                          ),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: sw(14),
                              vertical: sh(18),
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border(
                                right: BorderSide(
                                  color: const Color(0xFFE0E0E0),
                                  width: 1.5,
                                ),
                              ),
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(sw(16)),
                                bottomLeft: Radius.circular(sw(16)),
                              ),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  controller.selectedCountryFlag.value,
                                  style: TextStyle(fontSize: sw(26)),
                                ),
                                SizedBox(width: sw(6)),
                                Text(
                                  controller.selectedCountryCode.value,
                                  style: TextStyle(
                                    fontFamily: "Poppins",
                                    fontSize: sw(16),
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF212121),
                                  ),
                                ),
                                SizedBox(width: sw(4)),
                                Icon(
                                  Icons.arrow_drop_down,
                                  size: sw(26),
                                  color: const Color(0xFF2E8B57),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Phone Number Input
                        Expanded(
                          child: TextField(
                            controller: controller.phoneController,
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(15),
                            ],
                            decoration: InputDecoration(
                              hintText: "Enter Phone Number",
                              hintStyle: TextStyle(
                                fontFamily: "Montserrat",
                                color: const Color(0xFFBDBDBD),
                                fontSize: sw(15),
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: sw(16),
                                vertical: sh(18),
                              ),
                            ),
                            style: TextStyle(
                              fontFamily: "Poppins",
                              fontSize: sw(17),
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF212121),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: sh(40)),

                  // Send OTP Buttons
                  controller.isLoading.value
                      ? const CircularProgressIndicator(
                    color: Color(0xFF2E8B57),
                    strokeWidth: 3,
                  )
                      : Column(
                    children: [
                      // WhatsApp Button
                      Container(
                        width: double.infinity,
                        height: sh(56),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF25D366),
                              Color(0xFF1EBE57)
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(sw(16)),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF25D366)
                                  .withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ElevatedButton.icon(
                          onPressed: () =>
                              controller.sendOTP(isWhatsApp: true),
                          icon: SvgPicture.asset(
                            "assets/whatsapp.svg",
                            width: sw(22),
                            height: sw(22),
                            colorFilter: const ColorFilter.mode(
                              Colors.white,
                              BlendMode.srcIn,
                            ),
                          ),
                          label: Text(
                            "Continue with WhatsApp",
                            style: TextStyle(
                              fontFamily: "Poppins",
                              fontWeight: FontWeight.bold,
                              fontSize: sw(16),
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(sw(16)),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: sh(16)),

                      // SMS Button
                      Container(
                        width: double.infinity,
                        height: sh(56),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF2E8B57),
                              Color(0xFF26734A)
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(sw(16)),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF2E8B57)
                                  .withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ElevatedButton.icon(
                          onPressed: () =>
                              controller.sendOTP(isWhatsApp: false),
                          icon: SvgPicture.asset(
                            "assets/sms.svg",
                            width: sw(22),
                            height: sw(22),
                            colorFilter: const ColorFilter.mode(
                              Colors.white,
                              BlendMode.srcIn,
                            ),
                          ),
                          label: Text(
                            "Continue with SMS",
                            style: TextStyle(
                              fontFamily: "Poppins",
                              fontWeight: FontWeight.bold,
                              fontSize: sw(16),
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(sw(16)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: sh(32)),
                  // Already have account
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Already have an account? ",
                        style: TextStyle(
                          fontSize: sw(14),
                          fontFamily: "Montserrat",
                          color: const Color(0xFF757575),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          // This is already the login screen
                          Get.snackbar(
                            "Info",
                            "Soon.",
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor:
                            const Color(0xFF2E8B57).withOpacity(0.1),
                            colorText: const Color(0xFF2E8B57),
                          );
                        },
                        child: Text(
                          "Login",
                          style: TextStyle(
                            fontSize: sw(14),
                            fontFamily: "Montserrat",
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF2E8B57),
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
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