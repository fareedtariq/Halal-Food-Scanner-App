import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:halal_scanner/features/authentication/models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_flow_controller.dart';
import '../../../services/backend_api_service.dart';

class ProfileController extends GetxController {
  final formKey = GlobalKey<FormState>();

  final firstNameCtrl = TextEditingController();
  final lastNameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final contactCtrl = TextEditingController();
  final countryCtrl = TextEditingController(text: "Pakistan");
  final cityCtrl = TextEditingController();

  final isLoading = false.obs;

  final profileImage = Rx<File?>(null);
  final base64Image = ''.obs;
  // Add this in ProfileController
  var selectedCountryCode = '+92'.obs; // Default Pakistan

  final ImagePicker _picker = ImagePicker();

  // Example city list
  final cities = ["Karachi", "Lahore", "Islamabad", "Multan", "Rawalpindi"];
  final selectedCity = Rx<String?>(null);

  Object? _profileArguments;

  @override
  void onInit() {
    super.onInit();
    _profileArguments = Get.arguments;

    // Auto-fill phone number and country code from OTP screen
    if (_profileArguments is Map) {
      final args = _profileArguments as Map;
      contactCtrl.text = args['phone']?.toString() ?? '';
      selectedCountryCode.value = args['countryCode']?.toString() ?? '+92';
    }
  }

  Future<bool> requestPermissions(ImageSource source) async {
    if (Platform.isAndroid) {
      if (source == ImageSource.camera) {
        final status = await Permission.camera.request();
        if (!status.isGranted) {
          showSnack("Permission Denied", "Camera permission required");
          return false;
        }
      } else if (source == ImageSource.gallery) {
        if (await Permission.photos.isRestricted ||
            await Permission.photos.isDenied) {
          final status = await Permission.photos.request();
          if (!status.isGranted) {
            showSnack("Permission Denied", "Gallery permission required");
            return false;
          }
        }
        final status = await Permission.storage.request();
        if (!status.isGranted) {
          showSnack("Permission Denied", "Storage permission required");
          return false;
        }
      }
    }
    return true;
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      if (!await requestPermissions(source)) return;

      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxHeight: 1080,
        maxWidth: 1080,
      );

      if (picked == null) return;

      profileImage.value = File(picked.path);
      final bytes = await File(picked.path).readAsBytes();
      final mime = _getMimeType(picked.path);
      base64Image.value = 'data:image/$mime;base64,${base64Encode(bytes)}';
    } catch (e) {
      showSnack("Error", "Image picker error: $e");
    }
  }

  String _getMimeType(String path) {
    final ext = path.split('.').last.toLowerCase();
    if (ext == "png") return "png";
    if (ext == "webp") return "webp";
    return "jpeg";
  }

  String? validateEmail(String? v) {
    if (v == null || v.trim().isEmpty) return "Email is required";
    final regex = RegExp(r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!regex.hasMatch(v.trim())) return "Invalid email format";
    return null;
  }

  Future<void> saveAndContinue() async {
    if (FirebaseAuth.instance.currentUser == null) {
      showSnack("Sign in required", "Sign in to complete your profile");
      return;
    }

    if (!formKey.currentState!.validate()) {
      showSnack("Required field", "Enter your name to continue");
      return;
    }

    isLoading.value = true;

    try {
      // 1. Create the user object
      final name = firstNameCtrl.text.trim();
      final city = cityCtrl.text.trim();
      final savedProfile = await Get.find<BackendApiService>().saveProfile(
        name: name,
        city: city,
      );
      final user = UserModel(
        firstName: savedProfile['name']?.toString() ?? name,
        lastName: '',
        email: FirebaseAuth.instance.currentUser?.email ?? '',
        phone:
            savedProfile['phone']?.toString() ??
            FirebaseAuth.instance.currentUser?.phoneNumber ??
            contactCtrl.text,
        country: '',
        city: savedProfile['city']?.toString() ?? city,
        imageBase64: base64Image.value.isEmpty ? null : base64Image.value,
      );

      // 2. Save to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      String userJson = jsonEncode(user.toJson());
      await prefs.setString('user_profile', userJson);

      isLoading.value = false;
      showSnack("Success", "Profile saved successfully!");

      final arguments = _profileArguments is Map
          ? _profileArguments as Map
          : const {};
      final authStackDepth = arguments['authStackDepth'] is int
          ? arguments['authStackDepth'] as int
          : 1;
      await AuthFlowController.completeProtectedAction(
        request: AuthFlowController.requestFrom(arguments),
        authStackDepth: authStackDepth,
        completingProfile: true,
      );
    } on BackendApiException catch (error) {
      isLoading.value = false;
      showSnack("Profile not saved", error.message);
    } catch (e) {
      isLoading.value = false;
      showSnack("Error", "Failed to save profile: $e");
    }
  }

  void showSnack(String title, String message) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.black87,
      colorText: Colors.white,
      margin: const EdgeInsets.all(12),
      borderRadius: 8,
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void onClose() {
    firstNameCtrl.dispose();
    lastNameCtrl.dispose();
    emailCtrl.dispose();
    contactCtrl.dispose();
    countryCtrl.dispose();
    cityCtrl.dispose();
    super.onClose();
  }
}
