import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../../widgets/navbar/controller/nav_controller.dart';
import '../../../widgets/navbar/views/nav_view.dart';
import '../controller/home_controller.dart';


class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final HomeController controller = Get.put(HomeController(), permanent: true);
  final BottomNavbarController navbarController = Get.put(BottomNavbarController(), permanent: true);

  @override
  Widget build(BuildContext context) {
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
      const Center(child: Text('Orders Page', style: TextStyle(fontSize: 24))),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      // Modern 2025 AppBar with gradient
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

                return Row(
                  key: const ValueKey("normalAppBar"),
                  children: [
                    // Location with icon
                    Expanded(
                      child: GestureDetector(
                        onTap: controller.changeLocation,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.location_on,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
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
              }),
            ),
            actions: [
              // Search Button
              Container(
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: const Icon(Icons.search, color: Colors.white, size: 22),
                  onPressed: () => controller.toggleSearch(),
                ),
              ),

              // Notification Button with Badge
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.notifications_outlined,
                      color: Colors.white,
                      size: 22,
                    ),
                    onPressed: () => controller.toggleNotification(),
                  ),
                  Obx(() => controller.hasNotifications.value
                      ? Positioned(
                    right: 14,
                    top: 10,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Colors.red.shade400,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                    ),
                  )
                      : const SizedBox.shrink()),

                  // Notification Dropdown
                  Obx(() {
                    return controller.isNotificationOpen.value
                        ? Positioned(
                      right: 0,
                      top: 60,
                      child: Material(
                        elevation: 8,
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          width: 280,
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
              ),
            ],
          ),
        ),
      ),
      body: Obx(() => pages[navbarController.selectedIndex.value]),

      // Use custom bottom navbar
      bottomNavigationBar: BottomNavbarView(
        onTabChanged: (index) {
          // Close search when changing tabs
          if (controller.isSearching.value) {
            controller.toggleSearch();
          }
        },
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: ScanFAB(
        onPressed: controller.scanAction,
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

          /// Product Grid View with Flexible Height (Fixed Pixel Overflow)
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
                  childAspectRatio: 0.75, // Dynamic ratio instead of fixed height
                ),
                itemBuilder: (_, index) {
                  final product = controller.filteredProducts[index];
                  return _buildProductCard(
                    product['title'],
                    product['subtitle'],
                    product['color'],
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
            // Flexible image container
            Expanded(
              flex: 3,
              child: Container(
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
            ),
            // Flexible text container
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
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: sw(15),
                          color: Colors.grey.shade800,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(height: sh(4)),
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

    return Center(
      child: Icon(
        Icons.fastfood_rounded,
        size: sw(50),
        color: Colors.grey.shade400,
      ),
    );
  }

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