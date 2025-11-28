import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../controller/home_controller.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  // Use Get.put with permanent: true to ensure it stays in memory
  final HomeController controller = Get.put(HomeController(), permanent: true);

  @override
  Widget build(BuildContext context) {
    // Refresh the list when returning to this screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print('HomeScreen rebuilt. Products: ${controller.recentlyScanned.length}');
    });

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    const baseWidth = 440.0;
    const baseHeight = 956.0;

    double sw(double w) => w * screenWidth / baseWidth;
    double sh(double h) => h * screenHeight / baseHeight;

    final List<Widget> pages = [
      _buildHomePage(context, sw, sh),
      const Center(child: Text('Search Page', style: TextStyle(fontSize: 24))),
      const Center(child: Text('Profile Page', style: TextStyle(fontSize: 24))),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) {
            return SizeTransition(
              sizeFactor: animation,
              axisAlignment: -1,
              child: FadeTransition(opacity: animation, child: child),
            );
          },
          child: Obx(() {
            if (controller.isSearching.value) {
              return Container(
                key: const ValueKey("searchField"),
                height: 45,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: TextField(
                  controller: controller.searchController,
                  autofocus: true,
                  onChanged: controller.onSearchChanged,
                  style: const TextStyle(fontSize: 15),
                  decoration: InputDecoration(
                    hintText: "Search halal products...",
                    hintStyle: TextStyle(color: Colors.grey.shade500),
                    prefixIcon: SvgPicture.asset(
                      'assets/images/search.svg',
                      height: 24,
                      width: 24,
                      color: Colors.green.shade600,
                    ),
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

            return Row(
              key: const ValueKey("normalAppBar"),
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    icon: Icon(Icons.search, color: Colors.green.shade700, size: 28),
                    onPressed: () => controller.toggleSearch(),
                  ),
                ),

                Expanded(
                  child: GestureDetector(
                    onTap: controller.changeLocation,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.location_on, color: Colors.green.shade600, size: 28),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Obx(() => Text(
                            controller.location.value,
                            style: TextStyle(
                              color: Colors.grey.shade800,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          )),
                        ),
                        Icon(Icons.keyboard_arrow_down,
                            color: Colors.grey.shade600, size: 22),
                      ],
                    ),
                  ),
                ),

                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        icon: Icon(Icons.notifications_outlined,
                            color: Colors.green.shade700, size: 28),
                        onPressed: () => controller.toggleNotification(),
                      ),
                    ),

                    Obx(() => controller.hasNotifications.value
                        ? Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    )
                        : const SizedBox.shrink()),

                    Obx(() {
                      return controller.isNotificationOpen.value
                          ? Positioned(
                        right: -10,
                        top: 50,
                        child: Material(
                          elevation: 8,
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            width: 260,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      "Notifications",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 17,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.red.shade50,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        "3",
                                        style: TextStyle(
                                          color: Colors.red.shade700,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),

                                _buildNotificationItem(
                                  Icons.local_shipping_outlined,
                                  "Order shipped",
                                  "Your order #123 has been shipped",
                                  Colors.blue,
                                ),
                                _buildNotificationItem(
                                  Icons.discount_outlined,
                                  "Discount Offer",
                                  "New deals available today!",
                                  Colors.orange,
                                ),
                                _buildNotificationItem(
                                  Icons.system_update_outlined,
                                  "App Update",
                                  "Version 1.2.0 is now live!",
                                  Colors.green,
                                ),

                                const SizedBox(height: 12),

                                GestureDetector(
                                  onTap: () {
                                    controller.toggleNotification();
                                  },
                                  child: Center(
                                    child: Text(
                                      "View all notifications",
                                      style: TextStyle(
                                        color: Colors.green.shade700,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                          : const SizedBox.shrink();
                    }),
                  ],
                )
              ],
            );
          }),
        ),
      ),

      body: Obx(() => pages[controller.selectedIndex.value]),
      bottomNavigationBar: Obx(
            () => BottomAppBar(
          color: Colors.white,
          shape: const CircularNotchedRectangle(),
          notchMargin: sh(8),
          elevation: 10,
          child: SizedBox(
            height: sh(65),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(Icons.home_rounded, 0, controller, sw),
                _buildNavItem(Icons.search_rounded, 1, controller, sw),
                SizedBox(width: sw(80)),
                _buildNavItem(Icons.receipt_long_rounded, 3, controller, sw),
                _buildNavItem(Icons.person_rounded, 2, controller, sw),
              ],
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Container(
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
          onPressed: controller.scanAction,
          backgroundColor: Colors.green,
          elevation: 0,
          child: Icon(Icons.qr_code_scanner, size: sw(45), color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, int index, HomeController controller, double Function(double) sw) {
    final isSelected = controller.selectedIndex.value == index;
    return Expanded(
      child: InkWell(
        onTap: () => controller.changeTab(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.green : Colors.grey.shade400,
              size: sw(26),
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

  Widget _buildHomePage(
      BuildContext context, double Function(double) sw, double Function(double) sh) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Enhanced Banner with Gradient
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
                          backgroundColor: Colors.white70,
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

          /// Recently Scanned Title with Clear Button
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
                // Row(
                //   children: [
                //     // TEMPORARY: Test Storage Button
                //     IconButton(
                //       onPressed: () => controller.testStorage(),
                //       icon: Icon(Icons.storage, color: Colors.blue.shade600),
                //       tooltip: 'Test Storage',
                //     ),
                //     Obx(() => controller.recentlyScanned.isNotEmpty
                //         ? TextButton.icon(
                //       onPressed: () => _showClearConfirmation(context),
                //       icon: Icon(Icons.delete_outline, size: sw(18)),
                //       label: Text('Clear', style: TextStyle(fontSize: sw(14))),
                //       style: TextButton.styleFrom(
                //         foregroundColor: Colors.red,
                //       ),
                //     )
                //         : const SizedBox.shrink()),
                //   ],
                // ),
              ],
            ),
          ),

          SizedBox(height: sh(12)),

          /// Product Grid View with Empty State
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
                  mainAxisExtent: sh(190),
                ),
                itemBuilder: (_, index) {
                  final product = controller.filteredProducts[index];
                  return _buildProductCard(
                    product['title'],
                    product['subtitle'],
                    product['color'],
                    product['barcode'] ?? '',
                    product['image'] ?? '', // Pass the image URL
                    index,
                    sw,
                    sh,
                  );
                },
              );
            }),
          ),
          SizedBox(height: sh(80)),
        ],
      ),
    );
  }

  /// Empty State Widget
  Widget _buildEmptyState(double Function(double) sw, double Function(double) sh) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(sw(32)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.qr_code_scanner_outlined,
              size: sw(80),
              color: Colors.grey.shade400,
            ),
            SizedBox(height: sh(16)),
            Text(
              'No Products Scanned Yet',
              style: TextStyle(
                fontSize: sw(20),
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade700,
              ),
            ),
            SizedBox(height: sh(8)),
            Text(
              'Start scanning products to see them here',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: sw(14),
                color: Colors.grey.shade500,
              ),
            ),
            SizedBox(height: sh(24)),
            ElevatedButton.icon(
              onPressed: controller.scanAction,
              icon: Icon(Icons.qr_code_scanner, size: sw(22)),
              label: Text('Scan Your First Product', style: TextStyle(fontSize: sw(15))),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: sw(24),
                  vertical: sh(16),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(sw(30)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Show confirmation dialog before clearing history
  void _showClearConfirmation(BuildContext context) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: const [
            Icon(Icons.warning_rounded, color: Colors.orange),
            SizedBox(width: 10),
            Text('Clear History?'),
          ],
        ),
        content: const Text(
          'Are you sure you want to clear all recently scanned products? This action cannot be undone.',
          style: TextStyle(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.clearRecentlyScanned();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(IconData icon, String title, String desc, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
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
            // IMAGE BOX
            Container(
              height: sh(110),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.grey.shade100, Colors.grey.shade200],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(sw(20)),
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(sw(20)),
                ),
                child: _buildProductImage(imageUrl, sw),
              ),
            ),

            // TEXT AREA
            Padding(
              padding: EdgeInsets.all(sw(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: sw(15),
                      color: Colors.grey.shade800,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: sh(6)),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: sw(12),
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build product image for home screen cards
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
                    ? loadingProgress.cumulativeBytesLoaded /
                    loadingProgress.expectedTotalBytes!
                    : null,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return Center(
            child: Icon(
              Icons.fastfood_rounded,
              size: sw(50),
              color: Colors.grey.shade400,
            ),
          );
        },
      );
    }

    // No image URL - show placeholder icon
    return Center(
      child: Icon(
        Icons.fastfood_rounded,
        size: sw(50),
        color: Colors.grey.shade400,
      ),
    );
  }

  /// Show delete option when long pressing on product card
  void _showDeleteOption(int index, String title) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Remove Product?'),
        content: Text('Do you want to remove "$title" from your recently scanned list?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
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