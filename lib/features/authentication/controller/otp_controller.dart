import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_flow_controller.dart';
import 'auth_flow_policy.dart';

class OtpController extends GetxController {
  final isLoading = false.obs;
  final canResend = false.obs;
  final resendTimer = 30.obs;

  String verificationId = '';
  String phone = '';
  int? resendToken;
  AuthFlowRequest? _request;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final List<TextEditingController> otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> focusNodes = List.generate(6, (_) => FocusNode());

  Timer? _timer;
  bool _authenticationCompleted = false;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is! Map ||
        args['phoneNumber'] is! String ||
        args['verificationId'] is! String ||
        (args['phoneNumber'] as String).isEmpty ||
        (args['verificationId'] as String).isEmpty) {
      Get.snackbar(
        'Error',
        'Invalid verification data.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
      Get.back();
      return;
    }

    verificationId = args['verificationId'] as String;
    phone = args['phoneNumber'] as String;
    resendToken = args['resendToken'] as int?;
    _request = AuthFlowController.requestFrom(args);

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
      }
    });
  }

  void onOtpChanged(String value, int index) {
    final enteredDigits = value.replaceAll(RegExp(r'\D'), '');
    if (enteredDigits.length > 1) {
      final digits = AuthFlowPolicy.splitOtpDigits(enteredDigits);
      for (
        var digitIndex = 0;
        digitIndex < otpControllers.length;
        digitIndex++
      ) {
        final digit = digits[digitIndex];
        otpControllers[digitIndex].value = TextEditingValue(
          text: digit,
          selection: TextSelection.collapsed(offset: digit.length),
        );
      }

      if (isOtpComplete()) {
        focusNodes.last.requestFocus();
        verifyOTP();
      } else {
        final nextIndex = otpControllers.indexWhere(
          (controller) => controller.text.isEmpty,
        );
        if (nextIndex >= 0) focusNodes[nextIndex].requestFocus();
      }
      return;
    }

    if (enteredDigits.isNotEmpty && index < 5) {
      focusNodes[index + 1].requestFocus();
    } else if (enteredDigits.isEmpty && index > 0) {
      focusNodes[index - 1].requestFocus();
    }

    if (index == otpControllers.length - 1 && isOtpComplete()) verifyOTP();
  }

  bool isOtpComplete() =>
      otpControllers.every((controller) => controller.text.length == 1);

  String getOtpCode() =>
      otpControllers.map((controller) => controller.text).join();

  Future<void> verifyOTP() async {
    if (isLoading.value || _authenticationCompleted) return;
    if (!isOtpComplete()) {
      _showError('Please enter the complete verification code.');
      return;
    }

    isLoading.value = true;
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: getOtpCode(),
      );
      final userCredential = await _auth.signInWithCredential(credential);
      await _finishAuthentication(userCredential);
    } on FirebaseAuthException catch (error) {
      isLoading.value = false;
      final message = switch (error.code) {
        'invalid-verification-code' => 'The code you entered is incorrect.',
        'session-expired' =>
          'The verification code expired. Request a new code and try again.',
        'network-request-failed' =>
          'Check your internet connection and try again.',
        _ => 'Verification failed. Check the code or request a new one.',
      };
      _showError(message);
      focusNodes.first.requestFocus();
    } catch (_) {
      isLoading.value = false;
      _showError('Verification failed. Please try again.');
    }
  }

  Future<void> _finishAuthentication(UserCredential userCredential) async {
    if (_authenticationCompleted) return;
    _authenticationCompleted = true;
    isLoading.value = false;
    await AuthFlowController.finishAuthentication(
      credential: userCredential,
      phone: phone,
      request: _request,
      authStackDepth: 2,
    );
  }

  Future<void> resendOTP() async {
    if (isLoading.value || !canResend.value || phone.isEmpty) return;

    isLoading.value = true;
    _authenticationCompleted = false;
    try {
      _logPhoneAuth('Firebase phone verification resend request started.');
      await _auth.verifyPhoneNumber(
        phoneNumber: phone,
        timeout: const Duration(seconds: 60),
        forceResendingToken: resendToken,
        verificationCompleted: (credential) async {
          if (_authenticationCompleted) return;
          try {
            final userCredential = await _auth.signInWithCredential(credential);
            await _finishAuthentication(userCredential);
          } on FirebaseAuthException {
            isLoading.value = false;
            _showError('Phone verification could not be completed.');
          }
        },
        verificationFailed: (error) {
          _logPhoneAuth(
            'Firebase phone verification resend failed: '
            'code=${error.code}, message=${error.message ?? '(none)'}',
          );
          isLoading.value = false;
          final message = error.code == 'too-many-requests'
              ? 'Too many attempts. Try again later.'
              : error.code == 'network-request-failed'
              ? 'Check your internet connection and try again.'
              : 'Could not resend the verification code.';
          _showError(message);
        },
        codeSent: (newVerificationId, newResendToken) {
          _logPhoneAuth(
            'Firebase phone verification resend accepted: '
            'codeSent callback received.',
          );
          if (_authenticationCompleted) return;
          verificationId = newVerificationId;
          resendToken = newResendToken;
          isLoading.value = false;
          for (final controller in otpControllers) {
            controller.clear();
          }
          focusNodes.first.requestFocus();
          startResendTimer();
          Get.snackbar(
            'OTP Resent',
            'A new verification code was sent by SMS.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green.shade100,
            colorText: Colors.green.shade900,
          );
        },
        codeAutoRetrievalTimeout: (_) {
          _logPhoneAuth(
            'Firebase phone verification resend auto-retrieval timed out; '
            'manual SMS entry remains available.',
          );
        },
      );
    } on FirebaseAuthException catch (error) {
      _logPhoneAuth(
        'Firebase phone verification resend request failed: '
        'code=${error.code}, message=${error.message ?? '(none)'}',
      );
      isLoading.value = false;
      _showError(
        error.code == 'network-request-failed'
            ? 'Check your internet connection and try again.'
            : 'Could not resend the verification code.',
      );
    } catch (error) {
      _logPhoneAuth(
        'Firebase phone verification resend failed: '
        'code=non-firebase, message=$error',
      );
      isLoading.value = false;
      _showError('Could not resend the verification code.');
    }
  }

  void _logPhoneAuth(String message) {
    if (kDebugMode) debugPrint(message);
  }

  void _showError(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.red.shade100,
      colorText: Colors.red.shade900,
    );
  }

  @override
  void onClose() {
    _timer?.cancel();
    for (final controller in otpControllers) {
      controller.dispose();
    }
    for (final focusNode in focusNodes) {
      focusNode.dispose();
    }
    super.onClose();
  }
}
