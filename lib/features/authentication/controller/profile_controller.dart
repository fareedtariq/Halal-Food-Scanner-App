import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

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
  final ImagePicker _picker = ImagePicker();

  Future<bool> requestPermissions(ImageSource source) async {
    if (Platform.isAndroid) {
      if (source == ImageSource.camera) {
        final status = await Permission.camera.request();
        if (!status.isGranted) {
          showSnack("Permission Denied", "Camera permission required");
          return false;
        }
      } else if (source == ImageSource.gallery) {
        // Android 13+
        if (await Permission.photos.isRestricted || await Permission.photos.isDenied) {
          final status = await Permission.photos.request();
          if (!status.isGranted) {
            showSnack("Permission Denied", "Gallery permission required");
            return false;
          }
        }

        // Android <= 12
        if (Platform.operatingSystemVersion.contains("Android 12") ||
            Platform.operatingSystemVersion.contains("Android 11") ||
            Platform.operatingSystemVersion.contains("Android 10") ||
            Platform.operatingSystemVersion.contains("Android 9")) {
          final status = await Permission.storage.request();
          if (!status.isGranted) {
            showSnack("Permission Denied", "Storage permission required");
            return false;
          }
        }
      }
    }
    return true;
  }

  /// ---------------- IMAGE PICKING ----------------
  Future<void> pickImage(ImageSource source) async {
    try {
      if (!await requestPermissions(source)) return;

      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxHeight: 1080,
        maxWidth: 1080,
      );

      if (picked == null) {
        showSnack("Cancelled", "No image selected");
        return;
      }

      profileImage.value = File(picked.path);
      final bytes = await File(picked.path).readAsBytes();
      final mime = _getMimeType(picked.path);
      base64Image.value = 'data:image/$mime;base64,${base64Encode(bytes)}';
    } catch (e) {
      showSnack("Error", "Image picker error: $e");
    }
  }


  /// ---------------- PERMISSIONS ----------------
  Future<bool> _requestPermissions(ImageSource source) async {
    if (Platform.isAndroid) {
      // Camera permission (if using camera)
      if (source == ImageSource.camera) {
        final status = await Permission.camera.request();
        if (!status.isGranted) {
          showSnack("Permission Denied", "Camera permission required");
          return false;
        }
      }

      // Storage / gallery permissions
      if (source == ImageSource.gallery) {
        // Android 13+
        if (await Permission.photos.isRestricted || await Permission.photos.isDenied) {
          final status = await Permission.photos.request();
          if (!status.isGranted) {
            showSnack("Permission Denied", "Gallery permission required");
            return false;
          }
        }
        // Android <= 12
        final status = await Permission.storage.request();
        if (!status.isGranted) {
          showSnack("Permission Denied", "Storage permission required");
          return false;
        }
      }
    }

    return true;
  }

  String _getMimeType(String path) {
    final ext = path.split('.').last.toLowerCase();
    if (ext == "png") return "png";
    if (ext == "webp") return "webp";
    return "jpeg";
  }

  void clearImage() {
    profileImage.value = null;
    base64Image.value = '';
  }

  /// ---------------- EMAIL VALIDATOR ----------------
  String? validateEmail(String? v) {
    if (v == null || v.trim().isEmpty) return "Email is required";
    final regex = RegExp(r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!regex.hasMatch(v.trim())) return "Invalid email format";
    return null;
  }

  /// ---------------- SAVE PROFILE ----------------
  Future<void> saveAndContinue() async {
    if (!formKey.currentState!.validate()) {
      showSnack("Error", "Please fix the errors");
      return;
    }

    isLoading.value = true;

    // Simulate saving process
    await Future.delayed(const Duration(seconds: 1));

    isLoading.value = false;

    // Show success snackbar
    showSnack("Success", "Profile saved successfully!");

    // Navigate to HomeScreen and remove ProfileScreen from stack
    Get.offAllNamed('/home'); // OR Get.offAll(() => HomeScreen());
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
