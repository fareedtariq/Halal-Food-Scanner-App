import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:halal_scanner/services/permission_services.dart';
import '../../../routes/app_routes.dart';

class SplashController extends GetxController {
  var logoOpacity = 0.0.obs;
  var titleOpacity = 0.0.obs;
  var subtitleOpacity = 0.0.obs;
  var titleOffset = 20.0.obs;

  final box = GetStorage();

  @override
  void onInit() {
    super.onInit();
    _handleStartup();
  }

  Future<void> _handleStartup() async {
    // 1. Splash animation
    await _startAnimation();

    // 2. Permissions
    await PermissionService.requestLocation();
    await PermissionService.requestNotification();

    // 3. Check if user is logged in
    bool isLoggedIn = box.read("isLoggedIn") ?? false;

    if (isLoggedIn) {
      // User already logged in → go home
      Get.offAllNamed(AppRoutes.home);
    } else {
      // First time user → go to onboarding
      Get.offAllNamed(AppRoutes.onboarding);
    }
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
