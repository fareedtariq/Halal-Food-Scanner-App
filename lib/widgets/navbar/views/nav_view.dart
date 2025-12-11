import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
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
          color: Colors.white,
          shape: const CircularNotchedRectangle(),
          notchMargin: sh(8),
          elevation: 10,
          child: SizedBox(
            height: sh(65),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  svgPath: 'assets/icons/home.svg',
                  fallbackIcon: Icons.home_rounded,
                  label: 'Home',
                  index: 0,
                  controller: controller,
                  sw: sw,
                  onTap: onTabChanged,
                  currentIndex: currentIndex, // <--- Pass it down
                ),
                _buildNavItem(
                  svgPath: 'assets/icons/search.svg',
                  fallbackIcon: Icons.search_rounded,
                  label: 'Search',
                  index: 1,
                  controller: controller,
                  sw: sw,
                  onTap: onTabChanged,
                  currentIndex: currentIndex, // <--- Pass it down
                ),
                SizedBox(width: sw(80)), // Space for FAB
                _buildNavItem(
                  svgPath: 'assets/icons/history.svg',
                  fallbackIcon: Icons.receipt_long_rounded,
                  label: 'History',
                  index: 3,
                  controller: controller,
                  sw: sw,
                  onTap: onTabChanged,
                  currentIndex: currentIndex, // <--- Pass it down
                ),
                _buildNavItem(
                  svgPath: 'assets/icons/profile.svg',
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
    required String svgPath,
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
    final color = isSelected ? Colors.green : Colors.grey.shade400;

    return Expanded(
      child: InkWell(
        onTap: () {
          print('Tapped tab $index - $label');
          controller.changeTab(index);
          onTap?.call(index);
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Use FutureBuilder to handle SVG loading with proper error handling
            FutureBuilder(
              future: _loadSvg(svgPath),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  // Fallback to Material Icon if SVG fails
                  return Icon(
                    fallbackIcon,
                    size: sw(26),
                    color: color,
                  );
                }

                // Show SVG with proper color filter
                return SvgPicture.asset(
                  svgPath,
                  width: sw(26),
                  height: sw(26),
                  colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                  // Additional fallback
                  fit: BoxFit.contain,
                );
              },
            ),
            if (isSelected)
              Container(
                margin: const EdgeInsets.only(top: 4),
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Helper method to check if SVG exists
  Future<bool> _loadSvg(String path) async {
    try {
      final loader = SvgAssetLoader(path);
      await loader.loadBytes(null);
      return true;
    } catch (e) {
      throw Exception('Failed to load SVG: $path');
    }
  }
}

/// Floating Action Button Widget (Scan Button)
class ScanFAB extends StatelessWidget {
  final VoidCallback onPressed;

  const ScanFAB({
    super.key,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    const baseWidth = 440.0;
    double sw(double w) => w * screenWidth / baseWidth;

    return Container(
      width: sw(70),
      height: sw(70),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: FloatingActionButton(
        onPressed: onPressed,
        backgroundColor: Colors.green,
        elevation: 0,
        child: FutureBuilder(
          future: _checkSvgExists('assets/icons/scanner.svg'),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              // Use Material Icon as fallback
              return Icon(
                Icons.qr_code_scanner,
                size: sw(45),
                color: Colors.white,
              );
            }

            return SvgPicture.asset(
              'assets/icons/scanner.svg',
              width: sw(45),
              height: sw(45),
              colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
              fit: BoxFit.contain,
            );
          },
        ),
      ),
    );
  }

  Future<bool> _checkSvgExists(String path) async {
    try {
      final loader = SvgAssetLoader(path);
      await loader.loadBytes(null);
      return true;
    } catch (e) {
      throw Exception('SVG not found: $path');
    }
  }
}