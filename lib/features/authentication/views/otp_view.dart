import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../controller/otp_controller.dart';
import '../../../utils/constants/colors.dart';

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
      backgroundColor: FColors.grey100,
      appBar: AppBar(
        title: Text(
          "Verify OTP",
          style: TextStyle(
            fontFamily: "Poppins",
            fontWeight: FontWeight.bold,
            fontSize: sw(20),
            color: FColors.grey800,
          ),
        ),
        centerTitle: true,
        backgroundColor: FColors.grey100,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: FColors.grey800),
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
                      color: FColors.primaryColor.withValues(alpha: 0.18),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.message,
                      size: sw(50),
                      color: FColors.secondaryColor,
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
                      color: FColors.secondaryColor,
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
                      color: FColors.grey600,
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
                      color: FColors.grey800,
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
                      color: FColors.secondaryColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(sw(20)),
                    ),
                    child: Text(
                      "via SMS",
                      style: TextStyle(
                        fontFamily: "Poppins",
                        fontSize: sw(12),
                        color: FColors.secondaryColor,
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
                          child: Semantics(
                            label: 'Verification code digit ${index + 1}',
                            textField: true,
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
                                    color: FColors.grey300,
                                    width: 1.5,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(sw(12)),
                                  borderSide: const BorderSide(
                                    color: FColors.primaryColor,
                                    width: 2,
                                  ),
                                ),
                                filled: true,
                                fillColor: FColors.white,
                              ),
                              style: TextStyle(
                                fontFamily: "Poppins",
                                fontSize: sw(20),
                                fontWeight: FontWeight.bold,
                                color: FColors.grey800,
                              ),
                              onChanged: (value) =>
                                  controller.onOtpChanged(value, index),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: sh(40)),

                  // Verify Button
                  controller.isLoading.value
                      ? const CircularProgressIndicator(
                          color: FColors.secondaryColor,
                          strokeWidth: 3,
                        )
                      : SizedBox(
                          width: double.infinity,
                          height: sh(56),
                          child: ElevatedButton(
                            onPressed: controller.verifyOTP,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: FColors.secondaryColor,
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
                            color: FColors.grey600,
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
                              fontFamily: "Poppins",
                              fontWeight: FontWeight.bold,
                              color: controller.canResend.value
                                  ? FColors.secondaryColor
                                  : FColors.grey600,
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
