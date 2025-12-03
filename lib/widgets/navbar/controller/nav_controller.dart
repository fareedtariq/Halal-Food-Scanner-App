import 'package:get/get.dart';

class BottomNavbarController extends GetxController {
  // Selected index for bottom navigation
  var selectedIndex = 0.obs;

  /// Change the selected tab
  void changeTab(int index) {
    selectedIndex.value = index;
  }

  /// Get current selected index
  int get currentIndex => selectedIndex.value;

  /// Check if a specific tab is selected
  bool isTabSelected(int index) {
    return selectedIndex.value == index;
  }

  /// Reset to home tab
  void resetToHome() {
    selectedIndex.value = 0;
  }
}