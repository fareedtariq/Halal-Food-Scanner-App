import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../authentication/models/user_model.dart';

class AccountController extends GetxController {
  // Observables
  var user = Rxn<UserModel>(); // Holds the user data
  var isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadUserData();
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

  // Clear data and go to Login
  void logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Clears all local storage

    // Navigate to Login/Auth Screen
    // Change '/login' to whatever your actual login route name is
    Get.offAllNamed('/login');
  }
}