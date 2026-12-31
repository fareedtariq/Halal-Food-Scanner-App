import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../halal_lens_ui.dart';
import '../controller/nav_controller.dart';

class BottomNavbarView extends StatelessWidget {
  final Function(int)? onTabChanged;
  final VoidCallback? onScanPressed;
  final int currentIndex; // <--- 1. Added this variable

  const BottomNavbarView({
    super.key,
    this.onTabChanged,
    this.onScanPressed,
    required this.currentIndex, // <--- 2. Added to constructor
  });

  @override
  Widget build(BuildContext context) {
    // We keep the controller for the 'changeTab' method, but state comes from currentIndex
    final controller = Get.put(BottomNavbarController(), permanent: true);
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    const baseWidth = 440.0;
    const baseHeight = 956.0;

    double sw(double w) => w * screenWidth / baseWidth;
    double sh(double h) => h * screenHeight / baseHeight;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Removed Obx here because the parent (HomeScreen) handles the rebuild
        BottomAppBar(
          color: HalalLensColors.surface,
          shape: const CircularNotchedRectangle(),
          notchMargin: sh(7),
          elevation: 12,
          child: SizedBox(
            height: sh(72),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  fallbackIcon: Icons.home_rounded,
                  label: 'Home',
                  index: 0,
                  controller: controller,
                  sw: sw,
                  onTap: onTabChanged,
                  currentIndex: currentIndex, // <--- Pass it down
                ),
                _buildNavItem(
                  fallbackIcon: Icons.search_rounded,
                  label: 'Explore',
                  index: 1,
                  controller: controller,
                  sw: sw,
                  onTap: onTabChanged,
                  currentIndex: currentIndex, // <--- Pass it down
                ),
                SizedBox(width: sw(68)),
                _buildNavItem(
                  fallbackIcon: Icons.receipt_long_rounded,
                  label: 'History',
                  index: 3,
                  controller: controller,
                  sw: sw,
                  onTap: onTabChanged,
                  currentIndex: currentIndex, // <--- Pass it down
                ),
                _buildNavItem(
                  fallbackIcon: Icons.person_rounded,
                  label: 'Profile',
                  index: 2,
                  controller: controller,
                  sw: sw,
                  onTap: onTabChanged,
                  currentIndex: currentIndex, // <--- Pass it down
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNavItem({
    required IconData fallbackIcon,
    required String label,
    required int index,
    required BottomNavbarController controller,
    required double Function(double) sw,
    Function(int)? onTap,
    required int currentIndex, // <--- Receive it here
  }) {
    // 3. Logic Update: Use the passed index, not the controller's internal one
    final isSelected = currentIndex == index;
    final color = isSelected
        ? HalalLensColors.primary
        : HalalLensColors.neutral;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          print('Tapped tab $index - $label');
          controller.changeTab(index);
          onTap?.call(index);
        },
        child: Semantics(
          button: true,
          selected: isSelected,
          label: label,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(fallbackIcon, size: sw(22), color: color),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: sw(10),
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Floating Action Button Widget (Scan Button)
class ScanFAB extends StatelessWidget {
  final VoidCallback onPressed;

  const ScanFAB({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: HalalLensColors.primary.withOpacity(0.28),
            blurRadius: 18,
            spreadRadius: 2,
          ),
        ],
      ),
      child: FloatingActionButton(
        onPressed: onPressed,
        tooltip: 'Scan product',
        backgroundColor: HalalLensColors.primary,
        elevation: 0,
        child: const Icon(
          Icons.qr_code_scanner_rounded,
          size: 31,
          color: Colors.white,
        ),
      ),
    );
  }
}
