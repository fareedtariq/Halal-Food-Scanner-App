import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Needed for SystemNavigator
import 'package:get/get.dart';
import 'package:halal_scanner/features/home/views/account_view.dart';
import 'package:halal_scanner/features/home/views/history_view.dart';
import 'package:halal_scanner/features/home/views/search_view.dart';

// --- Controller & Widget Imports ---
import '../../../widgets/navbar/controller/nav_controller.dart';
import '../../../widgets/navbar/views/nav_view.dart';
import '../controller/home_controller.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final HomeController controller = Get.put(HomeController(), permanent: true);
  final BottomNavbarController navbarController = Get.put(BottomNavbarController(), permanent: true);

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
        backgroundColor: const Color(0xFFF8F9FA),

        // --- AppBar (Only used for Home) ---
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.green.shade600,
                  Colors.green.shade700,
                  Colors.teal.shade600,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.shade300.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              centerTitle: false,
              title: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Obx(() => controller.isSearching.value
                    ? _buildSearchField(controller)
                    : _buildLocationRow(controller)
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.search, color: Colors.white, size: 22),
                  onPressed: () => controller.toggleSearch(),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ),

        // --- Body (Always Home Content) ---
        body: _buildHomePage(context, sw, sh),

        // --- Bottom Navbar ---
        // FIX 2: Wrapped in Obx and added logic to reset tab on return
        bottomNavigationBar: Obx(() => BottomNavbarView(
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
                Get.to(() => const SearchScreen(), transition: Transition.fadeIn)
                // FIX 3: When coming back from Search, reset tab to 0
                    ?.then((_) => navbarController.changeTab(0));
                break;
              case 2:
              // Navigate to Account Page (Push new screen)
                Get.to(() => const AccountScreen(), transition: Transition.rightToLeft)
                // FIX 3: When coming back from Account, reset tab to 0
                    ?.then((_) => navbarController.changeTab(0));
                break;
              case 3:
                Get.to(() => const HistoryScreen(), transition: Transition.leftToRightWithFade)
                // FIX 3: When coming back from History, reset tab to 0
                    ?.then((_) => navbarController.changeTab(0));
                break;
            }

            // Reset search if open when leaving/clicking
            if (controller.isSearching.value) {
              controller.toggleSearch();
            }
          },
        )),

        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: ScanFAB(
          onPressed: controller.scanAction,
        ),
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
                      Obx(() => Text(
                        controller.location.value,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                        overflow: TextOverflow.ellipsis,
                      )),
                    ],
                  ),
                ),
                Icon(Icons.keyboard_arrow_down, color: Colors.white.withOpacity(0.8), size: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // --- Home Page Content ---

  Widget _buildHomePage(BuildContext context, double Function(double) sw, double Function(double) sh) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Banner
          Container(
            margin: EdgeInsets.all(sw(16)),
            height: sh(190),
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.green.shade600,
                  Colors.green.shade700,
                  Colors.green.shade800,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(sw(24)),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -30,
                  top: -30,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.1),
                    ),
                  ),
                ),
                Positioned(
                  left: -20,
                  bottom: -40,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.05),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(sw(20)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.verified_user_rounded,
                            color: Colors.white,
                            size: sw(28),
                          ),
                          SizedBox(width: sw(8)),
                          Text(
                            'Scan Halal Products',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: sw(22),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: sh(8)),
                      Text(
                        'Verify halal certification instantly\nwith AI-powered scanning',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: sw(13),
                          height: 1.4,
                        ),
                      ),
                      SizedBox(height: sh(16)),
                      ElevatedButton(
                        onPressed: () {
                          Get.find<HomeController>().scanAction();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.green.shade700,
                          padding: EdgeInsets.symmetric(
                            horizontal: sw(28),
                            vertical: sh(14),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(sw(30)),
                          ),
                          elevation: 0,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.qr_code_scanner, size: sw(20)),
                            SizedBox(width: sw(8)),
                            Text(
                              'Scan Now',
                              style: TextStyle(
                                fontSize: sw(15),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: sh(24)),

          /// Recently Scanned Title
          Padding(
            padding: EdgeInsets.symmetric(horizontal: sw(16)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Recently Scanned',
                      style: TextStyle(
                        fontSize: sw(22),
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    SizedBox(height: sh(4)),
                    Obx(() => Text(
                      '${controller.filteredProducts.length} items',
                      style: TextStyle(
                        fontSize: sw(14),
                        color: Colors.grey.shade600,
                      ),
                    )),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(height: sh(12)),

          /// Product Grid View
          Padding(
            padding: EdgeInsets.symmetric(horizontal: sw(14)),
            child: Obx(() {
              if (controller.filteredProducts.isEmpty) {
                return _buildEmptyState(sw, sh);
              }

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.filteredProducts.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: sw(12),
                  mainAxisSpacing: sh(12),
                  childAspectRatio: 0.75,
                ),
                itemBuilder: (_, index) {
                  final product = controller.filteredProducts[index];
                  return _buildProductCard(
                    product['title'],
                    product['subtitle'],
                    controller.getStatusColor(product['subtitle'] ?? ''),
                    product['barcode'] ?? '',
                    product['image'] ?? '',
                    index,
                    sw,
                    sh,
                  );
                },
              );
            }),
          ),
          SizedBox(height: sh(100)),
        ],
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildEmptyState(double Function(double) sw, double Function(double) sh) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(sw(32)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.qr_code_scanner_outlined, size: sw(80), color: Colors.grey.shade400),
            SizedBox(height: sh(16)),
            Text(
              'No Products Scanned Yet',
              style: TextStyle(fontSize: sw(20), fontWeight: FontWeight.bold, color: Colors.grey.shade700),
            ),
            SizedBox(height: sh(8)),
            Text(
              'Start scanning products to see them here',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: sw(14), color: Colors.grey.shade500),
            ),
            SizedBox(height: sh(24)),
            ElevatedButton.icon(
              onPressed: controller.scanAction,
              icon: Icon(Icons.qr_code_scanner, size: sw(22)),
              label: Text('Scan Your First Product', style: TextStyle(fontSize: sw(15))),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: sw(24), vertical: sh(16)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(sw(30))),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(
      String title,
      String subtitle,
      Color statusColor,
      String barcode,
      String imageUrl,
      int index,
      double Function(double) sw,
      double Function(double) sh,
      ) {
    return GestureDetector(
      onTap: () => controller.openProductDetail(barcode),
      onLongPress: () => _showDeleteOption(index, title),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(sw(20)),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.grey.shade100, Colors.grey.shade200],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(sw(20))),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(sw(20))),
                  child: _buildProductImage(imageUrl, sw),
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: EdgeInsets.all(sw(12)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: sw(15), color: Colors.grey.shade800),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(height: sh(4)),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: sw(12), color: statusColor, fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage(String imageUrl, double Function(double) sw) {
    if (imageUrl.isNotEmpty) {
      return Image.network(
        imageUrl,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: SizedBox(
              width: sw(30),
              height: sw(30),
              child: CircularProgressIndicator(
                strokeWidth: 2,
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                    : null,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return Center(child: Icon(Icons.fastfood_rounded, size: sw(50), color: Colors.grey.shade400));
        },
      );
    }
    return Center(child: Icon(Icons.fastfood_rounded, size: sw(50), color: Colors.grey.shade400));
  }

  void _showDeleteOption(int index, String title) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Remove Product?'),
        content: Text('Do you want to remove "$title" from your recently scanned list?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.removeScannedProduct(index);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }
}