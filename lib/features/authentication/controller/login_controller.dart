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

  // List of common countries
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
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Select Country Code',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2E8B57),
                ),
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: countries.length,
                itemBuilder: (context, index) {
                  final country = countries[index];
                  return ListTile(
                    leading: Text(
                      country['flag']!,
                      style: const TextStyle(fontSize: 28),
                    ),
                    title: Text(
                      country['name']!,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Text(
                      country['code']!,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: const Color(0xFF757575),
                      ),
                    ),
                    onTap: () {
                      selectedCountryCode.value = country['code']!;
                      selectedCountryFlag.value = country['flag']!;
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

  bool validatePhoneNumber(String phone) {
    // Check if phone number is between 7 and 15 digits
    return phone.length >= 7 && phone.length <= 15;
  }

  void sendOTP({required bool isWhatsApp}) async {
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

    if (!validatePhoneNumber(phone)) {
      Get.snackbar(
        "Error",
        "Please enter a valid phone number (7-15 digits)",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
      return;
    }

    isLoading.value = true;

    try {
      final fullPhoneNumber = '${selectedCountryCode.value}$phone';
      print("🔵 DEBUG: Attempting to send OTP to $fullPhoneNumber");

      await _auth.verifyPhoneNumber(
        phoneNumber: fullPhoneNumber,
        timeout: const Duration(seconds: 60),

        verificationCompleted: (PhoneAuthCredential credential) async {
          print("✅ DEBUG: Auto verification completed!");
          try {
            await _auth.signInWithCredential(credential);

            // ⭐ SAVE LOGIN STATUS
            final box = GetStorage();
            box.write("isLoggedIn", true);

            isLoading.value = false;

            Get.snackbar(
              "Success",
              "Phone number automatically verified!",
              snackPosition: SnackPosition.TOP,
              backgroundColor: Colors.green.shade100,
              colorText: Colors.green.shade900,
            );

            Get.offAllNamed("/home");  // ⭐ Go directly to home
          } catch (e) {
            isLoading.value = false;
            print("❌ DEBUG: Auto verification error: $e");
          }
        },


        verificationFailed: (FirebaseAuthException e) {
          isLoading.value = false;
          print("❌ DEBUG: Verification failed: ${e.code} - ${e.message}");
          Get.snackbar(
            "Verification Failed",
            "Firebase could not send OTP. ${e.message ?? e.code}",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.shade100,
            colorText: Colors.red.shade900,
          );
        },

        codeSent: (String verificationId, int? resendToken) {
          isLoading.value = false;
          print("✅ DEBUG: OTP SENT via Firebase!");
          print("🔑 Verification ID: $verificationId");
          Get.snackbar(
            "OTP Sent",
            "Firebase sent OTP to $fullPhoneNumber",
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.green.shade100,
            colorText: Colors.green.shade900,
            duration: const Duration(seconds: 4),
          );

          // Navigate to OTP screen
          Get.toNamed(
            "/otp",
            arguments: {
              'verificationId': verificationId,
              'phoneNumber': fullPhoneNumber,
              'isWhatsApp': isWhatsApp,
              'resendToken': resendToken,
            },
          );
        },

        codeAutoRetrievalTimeout: (String verificationId) {
          print("⏱️ DEBUG: Auto retrieval timeout: $verificationId");
        },
      );
    } catch (e) {
      isLoading.value = false;
      print("❌ DEBUG: Unexpected error: $e");
      Get.snackbar(
        "Error",
        "Unexpected error occurred:\n$e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
    }
  }


  @override
  void onClose() {
    phoneController.dispose();
    super.onClose();
  }
}
