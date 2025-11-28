import 'package:get/get.dart';

class WelcomeController extends GetxController {
  /// Navigate to Login Screen
  void goToLogin() {
    Get.toNamed("/login");
  }

  /// Navigate to Signup Screen
  void goToSignup() {
    Get.toNamed("/signup");
  }
}
