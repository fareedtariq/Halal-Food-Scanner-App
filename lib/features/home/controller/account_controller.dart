import 'dart:convert';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../authentication/models/user_model.dart';
import '../../authentication/controller/auth_flow_controller.dart';
import '../../authentication/controller/auth_flow_policy.dart';
import '../../../widgets/navbar/controller/nav_controller.dart';
import '../../../services/backend_api_service.dart';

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
      final localProfile = prefs.getString('user_profile');
      final localImage = localProfile == null
          ? null
          : UserModel.fromJson(
              Map<String, dynamic>.from(jsonDecode(localProfile) as Map),
            ).imageBase64;
      final profile = await Get.find<BackendApiService>().getProfile();
      final name = profile['name']?.toString() ?? '';
      final nameParts = name.split(RegExp(r'\s+'));
      user.value = UserModel(
        firstName: nameParts.isEmpty ? name : nameParts.first,
        lastName: nameParts.length < 2 ? '' : nameParts.skip(1).join(' '),
        email: FirebaseAuth.instance.currentUser?.email ?? '',
        phone:
            profile['phone']?.toString() ??
            FirebaseAuth.instance.currentUser?.phoneNumber ??
            '',
        country: '',
        city: profile['city']?.toString() ?? '',
        imageBase64: localImage,
      );
    } on BackendApiException catch (error) {
      user.value = null;
      Get.snackbar('Profile unavailable', error.message);
    } on FormatException {
      user.value = null;
      Get.snackbar('Profile unavailable', 'Saved account details are invalid.');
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
