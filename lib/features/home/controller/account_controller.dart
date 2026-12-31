import 'dart:convert';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../authentication/models/user_model.dart';
import '../../authentication/controller/auth_flow_controller.dart';
import '../../authentication/controller/auth_flow_policy.dart';
import '../../../widgets/navbar/controller/nav_controller.dart';

class AccountController extends GetxController {
  // Observables
  var user = Rxn<UserModel>(); // Holds the user data
  var isLoading = true.obs;
  var isLoggingOut = false.obs;

  @override
  void onInit() {
    super.onInit();
    if (FirebaseAuth.instance.currentUser == null) {
      Future.microtask(() {
        final navigator = Get.key.currentState;
        if (navigator?.canPop() ?? false) navigator!.pop<void>();
        AuthFlowController.requireAuthentication(
          const AuthFlowRequest(action: ProtectedAction.account),
        );
      });
    } else {
      loadUserData();
    }
  }

  // Fetch data from Local Storage
  void loadUserData() async {
    isLoading.value = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      String? userStr = prefs.getString('user_profile');

      if (userStr != null) {
        Map<String, dynamic> userMap = jsonDecode(userStr);
        user.value = UserModel.fromJson(userMap);
      }
    } catch (e) {
      Get.snackbar("Error", "Could not load profile data");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    if (isLoggingOut.value) return;
    isLoggingOut.value = true;
    try {
      await FirebaseAuth.instance.signOut();
      if (Get.isRegistered<BottomNavbarController>()) {
        Get.find<BottomNavbarController>().changeTab(0);
      }
      Get.offAllNamed('/home');
    } on FirebaseAuthException {
      isLoggingOut.value = false;
      Get.snackbar(
        'Sign out failed',
        'Could not sign out. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  void onClose() {
    if (Get.isRegistered<BottomNavbarController>()) {
      Get.find<BottomNavbarController>().changeTab(0);
    }
    super.onClose();
  }
}
