import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_storage/get_storage.dart';

class OtpController extends GetxController {
  var isLoading = false.obs;
  var canResend = false.obs;
  var resendTimer = 30.obs;

  String verificationId = "";
  String phone = "";
  bool isWhatsApp = false;
  int? resendToken;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  final List<TextEditingController> otpControllers =
  List.generate(6, (index) => TextEditingController());

  final List<FocusNode> focusNodes =
  List.generate(6, (index) => FocusNode());

  Timer? _timer;

  @override
  void onInit() {
    super.onInit();

    // 🔥 DEBUG: Fetching arguments
    final args = Get.arguments as Map<String, dynamic>?;

    if (args == null || args['phoneNumber'] == null || args['verificationId'] == null) {
      print("❌ DEBUG: Invalid OTP arguments received");
      Get.snackbar(
        "Error",
        "Invalid verification data!",
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
      Get.back();
      return;
    }

    verificationId = args['verificationId'] ?? '';
    phone = args['phoneNumber'] ?? '';
    isWhatsApp = args['isWhatsApp'] ?? false;
    resendToken = args['resendToken'];

    print("🔥 DEBUG: OTP screen initialized");
    print("🔥 DEBUG: Phone: $phone, VerificationID: $verificationId, ResendToken: $resendToken");

    Get.snackbar(
      "OTP Sent",
      isWhatsApp
          ? "OTP sent to $phone via WhatsApp"
          : "OTP sent to $phone via SMS",
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.green.shade100,
      colorText: Colors.green.shade900,
      duration: const Duration(seconds: 3),
    );

    startResendTimer();
  }

  void startResendTimer() {
    canResend.value = false;
    resendTimer.value = 30;

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendTimer.value > 0) {
        resendTimer.value--;
      } else {
        canResend.value = true;
        timer.cancel();
        print("🔥 DEBUG: OTP can be resent now");
      }
    });
  }

  void onOtpChanged(String value, int index) {
    if (value.isNotEmpty && index < 5) {
      focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      focusNodes[index - 1].requestFocus();
    }

    if (index == 5 && isOtpComplete()) {
      print("🔥 DEBUG: All OTP digits entered. Verifying...");
      verifyOTP();
    }
  }

  bool isOtpComplete() {
    return otpControllers.every((c) => c.text.isNotEmpty);
  }

  String getOtpCode() {
    return otpControllers.map((c) => c.text).join();
  }

  void verifyOTP() async {
    if (!isOtpComplete()) {
      print("❌ DEBUG: OTP incomplete");
      Get.snackbar(
        "Error",
        "Please enter complete OTP",
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
      return;
    }

    isLoading.value = true;

    try {
      final smsCode = getOtpCode();
      print("🔥 DEBUG: Verifying OTP code: $smsCode");

      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );

      UserCredential userCredential = await _auth.signInWithCredential(credential);

      isLoading.value = false;

      if (userCredential.user != null) {
        print("✅ DEBUG: OTP verified successfully");

        // ⭐ SAVE LOGIN STATUS
        final box = GetStorage();
        box.write("isLoggedIn", true);

        Get.snackbar(
          "Success",
          "Phone number verified successfully!",
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green.shade100,
          colorText: Colors.green.shade900,
        );
        Get.offAllNamed(
          "/profile",
          arguments: {'phone': phone},
        );
      }

    } on FirebaseAuthException catch (e) {
      isLoading.value = false;

      print("❌ DEBUG: OTP verification failed - Code: ${e.code}, Message: ${e.message}");

      String errorMessage = "Verification failed";

      if (e.code == 'invalid-verification-code') {
        errorMessage = "The code you entered is incorrect";
      } else if (e.code == 'session-expired') {
        errorMessage = "The verification code has expired. Please request a new one";
      } else {
        errorMessage = e.message ?? "Verification failed";
      }

      Get.snackbar(
        "Error",
        errorMessage,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );

      otpControllers.forEach((c) => c.clear());
      focusNodes.first.requestFocus();
    } catch (e) {
      isLoading.value = false;
      print("❌ DEBUG: Unexpected error during OTP verification: $e");
      Get.snackbar(
        "Error",
        "An unexpected error occurred: ${e.toString()}",
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
    }
  }

  void resendOTP() async {
    if (phone.isEmpty) return;

    isLoading.value = true;
    print("🔥 DEBUG: Resending OTP to $phone with token $resendToken");

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phone,
        timeout: const Duration(seconds: 60),
        forceResendingToken: resendToken,

        verificationCompleted: (PhoneAuthCredential credential) async {
          print("✅ DEBUG: Auto verification on resend triggered");
          try {
            await _auth.signInWithCredential(credential);
            Get.snackbar(
              "Success",
              "Phone number automatically verified!",
              snackPosition: SnackPosition.TOP,
              backgroundColor: Colors.green.shade100,
              colorText: Colors.green.shade900,
            );
            Get.offAllNamed("/profile");
          } catch (e) {
            print("❌ DEBUG: Auto verification error on resend: $e");
          }
        },

        verificationFailed: (FirebaseAuthException e) {
          isLoading.value = false;
          print("❌ DEBUG: verificationFailed on resend - ${e.code}: ${e.message}");

          String errorMessage = "Failed to resend OTP";
          if (e.code == 'too-many-requests') {
            errorMessage = "Too many requests. Please try again later";
          }

          Get.snackbar(
            "Error",
            errorMessage,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.shade100,
            colorText: Colors.red.shade900,
          );
        },

        codeSent: (String newVerificationId, int? newResendToken) {
          isLoading.value = false;

          verificationId = newVerificationId;
          resendToken = newResendToken;

          print("✅ DEBUG: OTP resent successfully. New VerificationID: $verificationId, New ResendToken: $resendToken");

          Get.snackbar(
            "OTP Resent",
            isWhatsApp
                ? "OTP sent again via WhatsApp to $phone"
                : "OTP sent again via SMS to $phone",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green.shade100,
            colorText: Colors.green.shade900,
          );

          otpControllers.forEach((c) => c.clear());
          focusNodes.first.requestFocus();

          startResendTimer();
        },

        codeAutoRetrievalTimeout: (String verificationId) {
          print("⏱ DEBUG: Auto retrieval timeout on resend: $verificationId");
        },
      );
    } catch (e) {
      isLoading.value = false;
      print("❌ DEBUG: Exception during OTP resend: $e");

      Get.snackbar(
        "Error",
        "Failed to resend OTP: ${e.toString()}",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    otpControllers.forEach((c) => c.dispose());
    focusNodes.forEach((f) => f.dispose());
    super.onClose();
  }
}
