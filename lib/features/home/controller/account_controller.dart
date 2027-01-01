import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../routes/app_routes.dart';
import '../../authentication/controller/auth_flow_controller.dart';
import '../../authentication/controller/auth_flow_policy.dart';
import '../../authentication/models/user_model.dart';
import '../../../widgets/navbar/controller/nav_controller.dart';

class AccountController extends GetxController {
  final user = Rxn<UserModel>();
  final isLoading = true.obs;
  final isLoggingOut = false.obs;

  @override
  void onInit() {
    super.onInit();
    if (FirebaseAuth.instance.currentUser == null) {
      isLoading.value = false;
      Future.microtask(() {
        final navigator = Get.key.currentState;
        if (navigator?.canPop() ?? false) navigator!.pop<void>();
        AuthFlowController.requireAuthentication(
          const AuthFlowRequest(action: ProtectedAction.account),
        );
      });
      return;
    }

    loadUserData();
  }

  Future<void> loadUserData() async {
    isLoading.value = true;
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      final preferences = await SharedPreferences.getInstance();
      final profileJson = preferences.getString('user_profile');
      if (profileJson == null) {
        user.value = UserModel(
          firstName: '',
          lastName: '',
          email: currentUser?.email ?? '',
          phone: currentUser?.phoneNumber ?? '',
          country: '',
          city: '',
        );
      } else {
        final decoded = jsonDecode(profileJson);
        if (decoded is! Map) {
          throw const FormatException('Saved account details are invalid.');
        }
        user.value = UserModel.fromJson(Map<String, dynamic>.from(decoded));
      }
    } on FormatException {
      user.value = null;
      Get.snackbar('Profile unavailable', 'Saved account details are invalid.');
    } catch (_) {
      user.value = null;
      Get.snackbar('Profile unavailable', 'Could not load your profile.');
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
      Get.offAllNamed(AppRoutes.home);
    } on FirebaseAuthException {
      isLoggingOut.value = false;
      Get.snackbar(
        'Sign out failed',
        'Could not sign out. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (_) {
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
