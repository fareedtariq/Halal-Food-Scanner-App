import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OnboardingController extends GetxController {
  var currentPage = 0.obs;
  final PageController pageController = PageController();

  void onPageChanged(int index) {
    currentPage.value = index;

    // When user reaches last page → auto navigate after 2 sec
    if (index == 2) {
      Future.delayed(const Duration(seconds: 2), () {
        if (currentPage.value == 2) {
          Get.offNamed("/welcome");
        }
      });
    }
  }
}
