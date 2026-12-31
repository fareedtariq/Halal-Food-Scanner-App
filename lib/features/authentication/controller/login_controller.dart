import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import '../../../routes/app_routes.dart';
import 'auth_flow_controller.dart';
import 'auth_flow_policy.dart';

class LoginController extends GetxController {
  var isLoading = false.obs;
  var selectedCountryCode = '+92'.obs; // Default Pakistan

  final phoneController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  AuthFlowRequest? _request;
  bool _authCompleted = false;
  bool _otpRouteOpened = false;
  int _requestGeneration = 0;

  @override
  void onInit() {
    super.onInit();
    _request = AuthFlowController.requestFrom(Get.arguments);
  }

  void onPhoneNumberChanged(PhoneNumber number) {
    final dialCode = number.dialCode;
    if (dialCode != null && dialCode.isNotEmpty) {
      selectedCountryCode.value = dialCode;
    }
  }

  /// SEND OTP via Firebase SMS
  Future<void> sendOTP() async {
    if (isLoading.value) return;
    final phone = phoneController.text.trim();

    if (phone.isEmpty) {
      Get.snackbar(
        "Error",
        "Please enter your phone number",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
      return;
    }

    final fullPhone = AuthFlowPolicy.normalizePhone(
      countryCode: selectedCountryCode.value,
      localNumber: phone,
    );
    if (fullPhone == null) {
      Get.snackbar(
        "Invalid Number",
        "Enter a valid phone number",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
      return;
    }

    isLoading.value = true;
    _authCompleted = false;
    _otpRouteOpened = false;
    final generation = ++_requestGeneration;

    try {
      _logPhoneAuth('Firebase phone verification request started.');
      await _auth.verifyPhoneNumber(
        phoneNumber: fullPhone,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (PhoneAuthCredential credential) async {
          if (generation != _requestGeneration || _authCompleted) return;
          _authCompleted = true;
          try {
            final userCredential = await _auth.signInWithCredential(credential);
            if (generation != _requestGeneration) return;
            isLoading.value = false;
            await AuthFlowController.finishAuthentication(
              credential: userCredential,
              phone: fullPhone,
              request: _request,
              authStackDepth: Get.currentRoute == AppRoutes.otp ? 2 : 1,
            );
          } on FirebaseAuthException {
            if (generation == _requestGeneration) {
              _authCompleted = false;
              isLoading.value = false;
              _showError("Phone verification could not be completed.");
            }
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          _logPhoneAuth(
            'Firebase phone verification failed: '
            'code=${e.code}, message=${e.message ?? '(none)'}',
          );
          if (generation != _requestGeneration) return;
          isLoading.value = false;

          String message = "Verification failed.";
          if (e.code == "invalid-phone-number") {
            message = "Invalid phone number format.";
          } else if (e.code == "quota-exceeded") {
            message = "SMS quota exceeded. Try later.";
          } else if (e.code == "too-many-requests") {
            message = "Too many attempts. Try again later.";
          }
          _showError(message);
        },
        codeSent: (String verificationId, int? resendToken) {
          _logPhoneAuth(
            'Firebase phone verification accepted: codeSent callback received.',
          );
          if (generation != _requestGeneration ||
              _authCompleted ||
              _otpRouteOpened) {
            return;
          }
          _otpRouteOpened = true;
          isLoading.value = false;
          Get.snackbar(
            "Verification Requested",
            "Check your SMS messages. If none arrives, wait and request a new code.",
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.green.shade100,
            colorText: Colors.green.shade900,
            duration: const Duration(seconds: 3),
          );

          Get.toNamed(
            AppRoutes.otp,
            arguments: {
              "verificationId": verificationId,
              "phoneNumber": fullPhone,
              "resendToken": resendToken,
              ...?_request?.toArguments(),
            },
          );
        },
        codeAutoRetrievalTimeout: (_) {
          _logPhoneAuth(
            'Firebase phone verification auto-retrieval timed out; '
            'manual SMS entry remains available.',
          );
        },
      );
    } on FirebaseAuthException catch (error) {
      _logPhoneAuth(
        'Firebase phone verification request failed: '
        'code=${error.code}, message=${error.message ?? '(none)'}',
      );
      if (generation != _requestGeneration) return;
      isLoading.value = false;
      _showError(
        error.code == 'network-request-failed'
            ? 'Check your internet connection and try again.'
            : 'Could not send a verification code. Try again.',
      );
    } catch (error) {
      _logPhoneAuth(
        'Firebase phone verification request failed: '
        'code=non-firebase, message=$error',
      );
      if (generation != _requestGeneration) return;
      isLoading.value = false;
      _showError('Could not send a verification code. Try again.');
    }
  }

  void _logPhoneAuth(String message) {
    if (kDebugMode) debugPrint(message);
  }

  void _showError(String message) {
    Get.snackbar(
      "Error",
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.shade100,
      colorText: Colors.red.shade900,
    );
  }

  @override
  void onClose() {
    _requestGeneration++;
    phoneController.dispose();
    super.onClose();
  }
}
