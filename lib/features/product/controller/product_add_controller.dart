import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import '../../authentication/controller/auth_flow_controller.dart';
import '../../authentication/controller/auth_flow_policy.dart';
import '../../../services/backend_api_service.dart';

class ProductAddController extends GetxController {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  var isLoading = false.obs;

  // --- TEXT CONTROLLERS ---
  TextEditingController? _barcodeController;
  TextEditingController get barcodeController =>
      _barcodeController ??= TextEditingController();
  String? _initializedBarcode;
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
    if (_barcodeController == null) {
      _barcodeController = TextEditingController(text: barcode);
    } else if (_initializedBarcode != barcode) {
      _barcodeController!.text = barcode;
    }
    _initializedBarcode = barcode;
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
      Get.snackbar(
        "Missing Fields",
        "Please fill in all required fields",
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;

    try {
      final image = selectedImage.value;
      final imageBase64 = image == null
          ? ''
          : 'data:image/${_imageMimeType(image.path)};base64,'
                '${base64Encode(await image.readAsBytes())}';
      await Get.find<BackendApiService>().submitProduct({
        'barcode': barcodeController.text.trim(),
        'productName': nameController.text.trim(),
        'brand': brandsController.text.trim(),
        'quantity': quantityController.text.trim(),
        'categories': categoriesController.text.trim(),
        'ingredients': ingredientsController.text.trim(),
        'nutrition': {
          'energy': energyController.text.trim(),
          'fat': fatController.text.trim(),
          'sugar': sugarController.text.trim(),
          'salt': saltController.text.trim(),
        },
        'imageBase64': imageBase64,
      });

      Get.snackbar(
        "Submitted for review",
        "The product will remain pending until reviewed.",
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );

      await Future.delayed(const Duration(seconds: 2));
      Get.back();
    } on BackendApiException catch (error) {
      Get.snackbar(
        'Submission failed',
        error.message,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } catch (error) {
      Get.snackbar(
        'Submission failed',
        'Could not prepare the product submission: $error',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  String _imageMimeType(String path) =>
      path.toLowerCase().endsWith('.png') ? 'png' : 'jpeg';

  @override
  void onClose() {
    _barcodeController?.dispose();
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
