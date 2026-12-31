import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Needed for SystemNavigator
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:halal_scanner/features/home/views/account_view.dart';
import 'package:halal_scanner/features/home/views/history_view.dart';
import 'package:halal_scanner/features/home/views/search_view.dart';
import '../../authentication/controller/auth_flow_controller.dart';
import '../../authentication/controller/auth_flow_policy.dart';

// --- Controller & Widget Imports ---
import '../../../widgets/navbar/controller/nav_controller.dart';
import '../../../widgets/navbar/views/nav_view.dart';
import '../../../widgets/halal_lens_ui.dart';
import '../controller/home_controller.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final HomeController controller = Get.put(HomeController(), permanent: true);
  final BottomNavbarController navbarController = Get.put(
    BottomNavbarController(),
    permanent: true,
  );

  @override
  Widget build(BuildContext context) {
    // --- Responsive Utils ---
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    const baseWidth = 440.0;
    const baseHeight = 956.0;

    double sw(double w) => w * screenWidth / baseWidth;
    double sh(double h) => h * screenHeight / baseHeight;

    // FIX 1: PopScope to handle Android Back Button Logic
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;

        // If the bottom nav is NOT on Home (0), force it to Home
        if (navbarController.selectedIndex.value != 0) {
          navbarController.changeTab(0);
        } else {
          // If already on Home, exit the app
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: HalalLensColors.background,

        // --- AppBar (Only used for Home) ---
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(78),
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [HalalLensColors.primary, HalalLensColors.darkGreen],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: HalalLensColors.darkGreen.withOpacity(0.18),
                  blurRadius: 16,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              centerTitle: false,
              title: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Obx(
                  () => controller.isSearching.value
                      ? _buildSearchField(controller)
                      : _buildLocationRow(controller),
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(
                    Icons.search_rounded,
                    color: Colors.white,
                    size: 23,
                  ),
                  onPressed: () => controller.toggleSearch(),
                  tooltip: 'Search products',
                ),
                const SizedBox(width: 10),
              ],
            ),
          ),
        ),

        // --- Body (Always Home Content) ---
        body: _buildHomePage(context, sw, sh),

        // --- Bottom Navbar ---
        // FIX 2: Wrapped in Obx and added logic to reset tab on return
        bottomNavigationBar: Obx(
          () => BottomNavbarView(
            // Ensure your BottomNavbarView accepts this 'currentIndex' to update visually!
            // If it doesn't, you might need to add it to your NavView constructor.
            currentIndex: navbarController.selectedIndex.value,

            onTabChanged: (index) {
              // 1. Update the controller immediately so the icon highlights
              navbarController.changeTab(index);

              switch (index) {
                case 0:
                  // Stay on Home
                  break;
                case 1:
                  Get.to(
                    () => const SearchScreen(),
                    transition: Transition.fadeIn,
                  )
                  // FIX 3: When coming back from Search, reset tab to 0
                  ?.then((_) => navbarController.changeTab(0));
                  break;
                case 2:
                  if (FirebaseAuth.instance.currentUser == null) {
                    AuthFlowController.requireAuthentication(
                      const AuthFlowRequest(action: ProtectedAction.account),
                    );
                    navbarController.changeTab(0);
                  } else {
                    Get.to(
                      () => const AccountScreen(),
                      transition: Transition.rightToLeft,
                    )?.then((_) => navbarController.changeTab(0));
                  }
                  break;
                case 3:
                  Get.to(
                    () => const HistoryScreen(),
                    transition: Transition.leftToRightWithFade,
                  )
                  // FIX 3: When coming back from History, reset tab to 0
                  ?.then((_) => navbarController.changeTab(0));
                  break;
              }

              // Reset search if open when leaving/clicking
              if (controller.isSearching.value) {
                controller.toggleSearch();
              }
            },
          ),
        ),

        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: ScanFAB(onPressed: controller.scanAction),
      ),
    );
  }

  // --- Helper Widgets: AppBar ---

  Widget _buildSearchField(HomeController controller) {
    return Container(
      key: const ValueKey("searchField"),
      height: 45,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
      child: TextField(
        controller: controller.searchController,
        autofocus: true,
        onChanged: controller.onSearchChanged,
        style: const TextStyle(fontSize: 15),
        decoration: InputDecoration(
          hintText: "Search halal products...",
          hintStyle: TextStyle(color: Colors.grey.shade500),
          prefixIcon: Icon(Icons.search, color: Colors.green.shade600),
          suffixIcon: IconButton(
            icon: Icon(Icons.close, color: Colors.grey.shade600),
            onPressed: () => controller.toggleSearch(),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.only(top: 10),
        ),
      ),
    );
  }

  Widget _buildLocationRow(HomeController controller) {
    return Row(
      key: const ValueKey("normalAppBar"),
      children: [
        Expanded(
          child: GestureDetector(
            onTap: controller.changeLocation,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.location_on, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Location',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Obx(
                        () => Text(
                          controller.location.value,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down,
                  color: Colors.white.withOpacity(0.8),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // --- Home Page Content ---

  Widget _buildHomePage(
    BuildContext context,
    double Function(double) sw,
    double Function(double) sh,
  ) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(sw(18), sh(20), sw(18), 0),
            child: ScannerHeroCard(onScan: controller.scanAction),
          ),

          SizedBox(height: sh(28)),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: sw(18)),
            child: Obx(() {
              final products = controller.filteredProducts;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: 'Recently scanned',
                    subtitle: '${controller.recentlyScanned.length} products',
                    actionLabel: 'See all',
                    onAction: () => Get.to(() => const HistoryScreen()),
                  ),
                  SizedBox(height: sh(14)),
                  if (products.isEmpty)
                    EmptyStateWidget(
                      icon: Icons.qr_code_scanner_rounded,
                      title: 'No products scanned yet',
                      description:
                          'Scan a barcode to review ingredients and product details.',
                      actionLabel: 'Scan your first product',
                      onAction: controller.scanAction,
                    )
                  else
                    ...products.take(4).toList().asMap().entries.map((entry) {
                      final product = entry.value;
                      final originalIndex = controller.recentlyScanned.indexOf(
                        product,
                      );
                      final barcode = product['barcode']?.toString() ?? '';
                      final timestamp = DateTime.tryParse(
                        product['timestamp']?.toString() ?? '',
                      );
                      final supportingText = timestamp == null
                          ? null
                          : 'Scanned ${MaterialLocalizations.of(context).formatShortDate(timestamp)}';
                      return Padding(
                        padding: EdgeInsets.only(bottom: sh(12)),
                        child: GestureDetector(
                          onLongPress: () => _showDeleteOption(
                            originalIndex,
                            product['title']?.toString() ?? 'product',
                          ),
                          child: ProductCard(
                            name: product['title']?.toString() ?? '',
                            brand: product['brand']?.toString() ?? '',
                            imageUrl: product['image']?.toString() ?? '',
                            status:
                                product['subtitle']?.toString() ?? 'unknown',
                            supportingText: supportingText,
                            onTap: barcode.isEmpty
                                ? null
                                : () => controller.openProductDetail(barcode),
                          ),
                        ),
                      );
                    }),
                ],
              );
            }),
          ),
          SizedBox(height: sh(100)),
        ],
      ),
    );
  }

  void _showDeleteOption(int index, String title) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Remove Product?'),
        content: Text(
          'Do you want to remove "$title" from your recently scanned list?',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.removeScannedProduct(index);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }
}
