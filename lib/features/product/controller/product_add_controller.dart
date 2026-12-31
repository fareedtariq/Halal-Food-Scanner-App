import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http; // Add this dependency in pubspec.yaml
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
      final XFile? image = await _picker.pickImage(source: source, imageQuality: 50);
      if (image != null) {
        selectedImage.value = File(image.path);
      }
    } catch (e) {
      Get.snackbar("Error", "Could not pick image",
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  // --- SUBMIT FUNCTION WITH BACKEND INTEGRATION ---
  Future<void> submitProduct() async {
    if (FirebaseAuth.instance.currentUser == null) {
      AuthFlowController.requireAuthentication(
        const AuthFlowRequest(action: ProtectedAction.productSubmission),
      );
      return;
    }

    await submitAfterAuthentication();
  }

  Future<void> submitAfterAuthentication() async {
    if (FirebaseAuth.instance.currentUser == null || isLoading.value) return;
    if (!formKey.currentState!.validate()) {
      Get.snackbar("Missing Fields", "Please fill in all required fields",
          backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    // 1. Start Loading
    isLoading.value = true;

    // 2. Prepare API Endpoint
    // TODO: Replace with your actual backend URL (e.g., http://192.168.1.5:3000/api/products)
    const String apiUrl = "https://your-api-domain.com/api/products";

    try {
      // 3. Create Multipart Request (For Text + File)
      var request = http.MultipartRequest('POST', Uri.parse(apiUrl));

      // 4. Add Text Fields
      request.fields['barcode'] = barcodeController.text;
      request.fields['name'] = nameController.text;
      request.fields['brand'] = brandsController.text;
      request.fields['quantity'] = quantityController.text;
      request.fields['categories'] = categoriesController.text;
      request.fields['ingredients'] = ingredientsController.text;

      // Nutrition fields (send as JSON string or individual fields depending on your backend)
      request.fields['energy'] = energyController.text;
      request.fields['fat'] = fatController.text;
      request.fields['sugar'] = sugarController.text;
      request.fields['salt'] = saltController.text;

      // 5. Add Image File (If selected)
      if (selectedImage.value != null) {
        var stream = http.ByteStream(selectedImage.value!.openRead());
        var length = await selectedImage.value!.length();

        var multipartFile = http.MultipartFile(
          'product_image', // This name must match what your backend expects
          stream,
          length,
          filename: selectedImage.value!.path.split('/').last,
        );
        request.files.add(multipartFile);
      }

      // 6. Send Request
      var response = await request.send();

      // 7. Handle Response
      if (response.statusCode == 200 || response.statusCode == 201) {
        // Success!
        Get.snackbar(
          "Success",
          "Product added to database!",
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2),
        );

        // Wait a moment so user sees the message, then close
        await Future.delayed(const Duration(seconds: 2));
        Get.back();

      } else {
        // Server Error
        Get.snackbar(
          "Server Error",
          "Failed to save product. Code: ${response.statusCode}",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }

    } catch (e) {
      // Network/App Error
      Get.snackbar(
        "Connection Error",
        "Could not connect to server: $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      print("Error uploading product: $e");
    } finally {
      isLoading.value = false;
    }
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