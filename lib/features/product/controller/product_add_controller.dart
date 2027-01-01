import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import '../../authentication/controller/auth_flow_controller.dart';
import '../../authentication/controller/auth_flow_policy.dart';

class ProductAddController extends GetxController {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  var isLoading = false.obs;

  // --- TEXT CONTROLLERS ---
  late TextEditingController barcodeController;
  final TextEditingController nameController = TextEditingController();
  final TextEditingController brandsController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController categoriesController = TextEditingController();
  final TextEditingController ingredientsController = TextEditingController();

  // --- NUTRITION CONTROLLERS ---
  final TextEditingController energyController = TextEditingController();
  final TextEditingController fatController = TextEditingController();
  final TextEditingController sugarController = TextEditingController();
  final TextEditingController saltController = TextEditingController();

  // --- IMAGE PICKER ---
  var selectedImage = Rxn<File>();
  final ImagePicker _picker = ImagePicker();

  void initWithBarcode(String barcode) {
    barcodeController = TextEditingController(text: barcode);
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 50,
      );
      if (image != null) {
        selectedImage.value = File(image.path);
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        "Could not pick image",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Submission remains unavailable until a backend is intentionally added.
  Future<void> submitProduct() async {
    if (FirebaseAuth.instance.currentUser == null) {
      AuthFlowController.requireAuthentication(
        const AuthFlowRequest(action: ProtectedAction.productSubmission),
      );
      return;
    }

    Get.snackbar(
      "Submission unavailable",
      "Product submission is not available yet.",
      backgroundColor: Colors.orange,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  void onClose() {
    barcodeController.dispose();
    nameController.dispose();
    brandsController.dispose();
    quantityController.dispose();
    categoriesController.dispose();
    ingredientsController.dispose();
    energyController.dispose();
    fatController.dispose();
    sugarController.dispose();
    saltController.dispose();
    super.onClose();
  }
}
