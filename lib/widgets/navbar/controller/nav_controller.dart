import 'package:get/get.dart';

class BottomNavbarController extends GetxController {
  // Selected index for bottom navigation
  var selectedIndex = 0.obs;

  /// Change the selected tab
  void changeTab(int index) {
    selectedIndex.value = index;
  }

  /// Helper to jump directly to Profile/Account tab
  /// (Assuming Profile is the last tab, e.g., index 3)
  void goToProfileTab() {
    selectedIndex.value = 3;
  }

  /// Get current selected index
  int get currentIndex => selectedIndex.value;
}