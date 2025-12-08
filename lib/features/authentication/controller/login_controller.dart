import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_storage/get_storage.dart';

class LoginController extends GetxController {
  var isLoading = false.obs;
  var selectedCountryCode = '+92'.obs; // Default Pakistan
  var selectedCountryFlag = '🇵🇰'.obs;

  final phoneController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Country List
  final List<Map<String, String>> countries = [
    {'code': '+92', 'flag': '🇵🇰', 'name': 'Pakistan'},
    {'code': '+1', 'flag': '🇺🇸', 'name': 'United States'},
    {'code': '+44', 'flag': '🇬🇧', 'name': 'United Kingdom'},
    {'code': '+91', 'flag': '🇮🇳', 'name': 'India'},
    {'code': '+971', 'flag': '🇦🇪', 'name': 'UAE'},
    {'code': '+966', 'flag': '🇸🇦', 'name': 'Saudi Arabia'},
    {'code': '+60', 'flag': '🇲🇾', 'name': 'Malaysia'},
    {'code': '+62', 'flag': '🇮🇩', 'name': 'Indonesia'},
    {'code': '+90', 'flag': '🇹🇷', 'name': 'Turkey'},
    {'code': '+20', 'flag': '🇪🇬', 'name': 'Egypt'},
  ];

  /// Show bottom sheet
  void showCountryCodePicker() {
    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Select Country Code',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E8B57),
                ),
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView.builder(
                itemCount: countries.length,
                itemBuilder: (context, index) {
                  final c = countries[index];
                  return ListTile(
                    leading: Text(c['flag']!, style: const TextStyle(fontSize: 28)),
                    title: Text(
                      c['name']!,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Text(
                      c['code']!,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        color: Color(0xFF757575),
                      ),
                    ),
                    onTap: () {
                      selectedCountryCode.value = c['code']!;
                      selectedCountryFlag.value = c['flag']!;
                      Get.back();
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  /// Validate phone number
  bool validatePhoneNumber(String phone) {
    return phone.length >= 7 && phone.length <= 15;
  }

  /// SEND OTP via Firebase SMS
  void sendOTP() async {
    final phone = phoneController.text.trim();

    if (phone.isEmpty) {
      Get.snackbar("Error", "Please enter your phone number",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade100,
          colorText: Colors.red.shade900);
      return;
    }

    if (!validatePhoneNumber(phone)) {
      Get.snackbar(
        "Invalid Number",
        "Enter a valid phone number (7–15 digits)",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
      return;
    }

    final fullPhone = '${selectedCountryCode.value}$phone';
    print("📱 Sending OTP to: $fullPhone");

    isLoading.value = true;

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: fullPhone,
        timeout: const Duration(seconds: 60),

        /// Auto-verification (sometimes in Pakistan)
        verificationCompleted: (PhoneAuthCredential credential) async {
          print("✅ Auto verification completed!");
          try {
            await _auth.signInWithCredential(credential);
            GetStorage().write("isLoggedIn", true);

            isLoading.value = false;
            Get.snackbar("Success", "Phone automatically verified!",
                snackPosition: SnackPosition.TOP,
                backgroundColor: Colors.green.shade100,
                colorText: Colors.green.shade900);

            Get.offAllNamed("/home");
          } catch (e) {
            print("❌ Auto verification error: $e");
            isLoading.value = false;
          }
        },

        /// Verification Failed
        verificationFailed: (FirebaseAuthException e) {
          isLoading.value = false;

          print("❌ Verification failed: ${e.code} - ${e.message}");

          String message = "Verification failed.";

          if (e.code == "invalid-phone-number") {
            message = "Invalid phone number format.";
          } else if (e.code == "quota-exceeded") {
            message = "SMS quota exceeded. Try later.";
          } else if (e.code == "too-many-requests") {
            message = "Too many attempts. Try again later.";
          }

          Get.snackbar("Error", message,
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.red.shade100,
              colorText: Colors.red.shade900);
        },

        /// SMS sent → go to OTP screen
        codeSent: (String verificationId, int? resendToken) {
          isLoading.value = false;

          print("📩 OTP SENT! VerificationId: $verificationId");

          Get.snackbar("OTP Sent", "Check your SMS box!",
              snackPosition: SnackPosition.TOP,
              backgroundColor: Colors.green.shade100,
              colorText: Colors.green.shade900,
              duration: const Duration(seconds: 3));

          Get.toNamed("/otp", arguments: {
            "verificationId": verificationId,
            "phoneNumber": fullPhone,
            "resendToken": resendToken,
          });
        },

        /// Auto timeout after 60 seconds
        codeAutoRetrievalTimeout: (String verificationId) {
          print("⏳ Auto retrieval timeout: $verificationId");
        },
      );
    } catch (e) {
      isLoading.value = false;
      print("❌ Unexpected error: $e");
      Get.snackbar("Error", "$e",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade100,
          colorText: Colors.red.shade900);
    }
  }

  @override
  void onClose() {
    phoneController.dispose();
    super.onClose();
  }
}
