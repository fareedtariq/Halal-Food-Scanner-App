import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:halal_scanner/services/permission_services.dart';
import '../../../routes/app_routes.dart';

class SplashController extends GetxController {
  var logoOpacity = 0.0.obs;
  var titleOpacity = 0.0.obs;
  var subtitleOpacity = 0.0.obs;
  var titleOffset = 20.0.obs;

  @override
  void onInit() {
    super.onInit();
    _handleStartup();
  }

  Future<void> _handleStartup() async {
    // 1. Splash animation
    await _startAnimation();

    // 2. Navigate before requesting permissions so permission prompts or a
    // location timeout cannot keep the app on the splash screen.
    final isLoggedIn = FirebaseAuth.instance.currentUser != null;

    if (isLoggedIn) {
      Get.offAllNamed(AppRoutes.home);
    } else {
      Get.offAllNamed(AppRoutes.onboarding);
    }

    await PermissionService.requestNotification();
  }

  Future<void> _startAnimation() async {
    await Future.delayed(const Duration(milliseconds: 300));
    logoOpacity.value = 1;

    await Future.delayed(const Duration(milliseconds: 500));
    titleOpacity.value = 1;
    titleOffset.value = 0;

    await Future.delayed(const Duration(milliseconds: 300));
    subtitleOpacity.value = 1;

    await Future.delayed(const Duration(seconds: 1));
  }
}
