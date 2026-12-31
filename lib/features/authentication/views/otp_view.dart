import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../controller/otp_controller.dart';

class OtpView extends StatelessWidget {
  const OtpView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OtpController());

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
          "Verify OTP",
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: sw(24)),
            child: Obx(
              () => Column(
                children: [
                  SizedBox(height: sh(40)),

                  // OTP Icon
                  Container(
                    width: sw(100),
                    height: sw(100),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E8B57).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.message,
                      size: sw(50),
                      color: const Color(0xFF2E8B57),
                    ),
                  ),
                  SizedBox(height: sh(32)),

                  // Title
                  Text(
                    "Verification Code",
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontWeight: FontWeight.bold,
                      fontSize: sw(28),
                      color: const Color(0xFF2E8B57),
                    ),
                  ),
                  SizedBox(height: sh(12)),

                  // Subtitle
                  Text(
                    "We've sent a code to",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: "Montserrat",
                      fontSize: sw(15),
                      color: const Color(0xFF757575),
                    ),
                  ),
                  SizedBox(height: sh(8)),

                  // Phone Number
                  Text(
                    controller.phone,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontSize: sw(16),
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF212121),
                    ),
                  ),
                  SizedBox(height: sh(8)),

                  // Method Info
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: sw(16),
                      vertical: sh(8),
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E8B57).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(sw(20)),
                    ),
                    child: Text(
                      "via SMS",
                      style: TextStyle(
                        fontFamily: "Montserrat",
                        fontSize: sw(12),
                        color: const Color(0xFF2E8B57),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(height: sh(48)),

                  // OTP Input Fields (6 digits)
                  AutofillGroup(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(
                        6,
                        (index) => SizedBox(
                          width: sw(48),
                          height: sh(60),
                          child: TextField(
                            controller: controller.otpControllers[index],
                            focusNode: controller.focusNodes[index],
                            textAlign: TextAlign.center,
                            keyboardType: TextInputType.number,
                            textInputAction: index == 5
                                ? TextInputAction.done
                                : TextInputAction.next,
                            autofillHints: const [AutofillHints.oneTimeCode],
                            maxLength: 6,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(6),
                            ],
                            decoration: InputDecoration(
                              counterText: "",
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(sw(12)),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE0E0E0),
                                  width: 1.5,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(sw(12)),
                                borderSide: const BorderSide(
                                  color: Color(0xFF2E8B57),
                                  width: 2,
                                ),
                              ),
                              filled: true,
                              fillColor: const Color(0xFFF5F5F5),
                            ),
                            style: TextStyle(
                              fontFamily: "Poppins",
                              fontSize: sw(20),
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF212121),
                            ),
                            onChanged: (value) =>
                                controller.onOtpChanged(value, index),
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: sh(40)),

                  // Verify Button
                  controller.isLoading.value
                      ? const CircularProgressIndicator(
                          color: Color(0xFF2E8B57),
                          strokeWidth: 3,
                        )
                      : SizedBox(
                          width: double.infinity,
                          height: sh(56),
                          child: ElevatedButton(
                            onPressed: controller.verifyOTP,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2E8B57),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(sw(16)),
                              ),
                            ),
                            child: Text(
                              "Verify & Continue",
                              style: TextStyle(
                                fontFamily: "Poppins",
                                fontWeight: FontWeight.bold,
                                fontSize: sw(18),
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                  SizedBox(height: sh(24)),

                  // Resend Code
                  Obx(
                    () => Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Didn't receive the code? ",
                          style: TextStyle(
                            fontSize: sw(14),
                            fontFamily: "Montserrat",
                            color: const Color(0xFF757575),
                          ),
                        ),
                        GestureDetector(
                          onTap: controller.canResend.value
                              ? controller.resendOTP
                              : null,
                          child: Text(
                            controller.canResend.value
                                ? "Resend"
                                : "Resend in ${controller.resendTimer.value}s",
                            style: TextStyle(
                              fontSize: sw(14),
                              fontFamily: "Montserrat",
                              fontWeight: FontWeight.bold,
                              color: controller.canResend.value
                                  ? const Color(0xFF2E8B57)
                                  : const Color(0xFF9E9E9E),
                              decoration: controller.canResend.value
                                  ? TextDecoration.underline
                                  : TextDecoration.none,
                            ),
                          ),
                        ),
                      ],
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
