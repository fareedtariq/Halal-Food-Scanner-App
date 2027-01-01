import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../routes/app_routes.dart';

class OnboardingController extends GetxController {
  var currentPage = 0.obs;
  final isCompleting = false.obs;
  final PageController pageController = PageController();

  void onPageChanged(int index) {
    currentPage.value = index;
  }

  Future<void> nextPage() async {
    if (currentPage.value < 2) {
      await pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      await completeOnboarding();
    }
  }

  Future<void> completeOnboarding() async {
    if (isCompleting.value) return;
    isCompleting.value = true;
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool('onboarding_complete', true);
      Get.offAllNamed(AppRoutes.home);
    } catch (_) {
      isCompleting.value = false;
      Get.snackbar(
        'Could not save your choice',
        'Please try again to continue.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
