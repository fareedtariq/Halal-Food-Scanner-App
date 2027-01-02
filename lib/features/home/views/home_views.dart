import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/design_tokens.dart';
import '../../../widgets/design/design_widgets.dart';
import '../controller/home_controller.dart';
import 'account_view.dart';
import 'history_view.dart';
import 'search_view.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key, HomeController? controller})
    : controller = controller ?? _getController();

  final HomeController controller;

  static HomeController _getController() {
    if (Get.isRegistered<HomeController>()) return Get.find<HomeController>();
    return Get.put(HomeController(), permanent: true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: DesignTokens.forest,
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _topBar(),
                const SizedBox(height: 20),
                const Text.rich(
                  TextSpan(
                    style: TextStyle(
                      fontSize: 34,
                      height: 40 / 34,
                      letterSpacing: -0.8,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                    children: [
                      TextSpan(text: 'Check it before\nyou '),
                      TextSpan(
                        text: 'eat it.',
                        style: TextStyle(color: DesignTokens.gold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _searchEntry(context),
                const SizedBox(height: 24),
              ],
            ),
          ),
          Expanded(child: _recentScans()),
        ],
      ),
    ),
    bottomNavigationBar: DesignBottomNavigation(
      onHome: () {},
      onScan: controller.scanAction,
      onHistory: () => Get.to(() => const HistoryScreen()),
    ),
  );

  Widget _topBar() => Row(
    children: [
      const DesignIcon('assets/design/icons/logo-small.svg', size: 30),
      const SizedBox(width: 10),
      const Text(
        'HalalScans',
        style: TextStyle(
          color: Colors.white,
          fontSize: 17,
          fontWeight: FontWeight.w800,
        ),
      ),
      const Spacer(),
      Semantics(
        button: true,
        label: 'Profile',
        child: InkWell(
          onTap: () => Get.to(() => const AccountScreen()),
          customBorder: const CircleBorder(),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF124239),
              border: Border.all(color: const Color(0xFF3D675E)),
            ),
            alignment: Alignment.center,
            child: const DesignIcon(
              'assets/design/icons/profile.svg',
              size: 22,
              color: Colors.white,
            ),
          ),
        ),
      ),
    ],
  );

  Widget _searchEntry(BuildContext context) => Semantics(
    button: true,
    label: 'Search by product name',
    child: InkWell(
      onTap: () => Get.to(() => const SearchScreen()),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: DesignTokens.card,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          children: [
            DesignIcon(
              'assets/design/icons/search.svg',
              size: 20,
              color: DesignTokens.forest,
            ),
            SizedBox(width: 12),
            Text(
              'Search by product name',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: DesignTokens.mutedText,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _recentScans() => Container(
    decoration: const BoxDecoration(
      color: DesignTokens.background,
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent scans',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: DesignTokens.text,
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Obx(() {
            final products = controller.filteredProducts;
            if (products.isEmpty) {
              return const Align(
                alignment: Alignment.topCenter,
                child: _EmptyRecentScans(),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.only(bottom: 16),
              itemCount: products.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final product = products[index];
                return _RecentScanCard(
                  product: product,
                  onTap: () => controller.openProductDetail(
                    product['barcode']?.toString() ?? '',
                  ),
                );
              },
            );
          }),
        ),
      ],
    ),
  );
}

class _EmptyRecentScans extends StatelessWidget {
  const _EmptyRecentScans();

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    height: 174,
    decoration: BoxDecoration(
      color: DesignTokens.card,
      borderRadius: BorderRadius.circular(20),
    ),
    child: const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        DesignIcon(
          'assets/design/icons/scan-medium.svg',
          size: 56,
          color: DesignTokens.forest,
        ),
        SizedBox(height: 12),
        Text(
          'Point your camera at a barcode.\nNo sign-up needed.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            height: 1.45,
            color: DesignTokens.mutedText,
          ),
        ),
      ],
    ),
  );
}

class _RecentScanCard extends StatelessWidget {
  const _RecentScanCard({required this.product, required this.onTap});

  final Map<String, dynamic> product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final title = product['title']?.toString() ?? 'Unknown product';
    final status = product['subtitle']?.toString() ?? 'Not verified';
    final image = product['image']?.toString() ?? '';

    return Semantics(
      button: true,
      label: 'Open $title',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: DesignCard(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: DesignTokens.placeholder,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: image.isEmpty
                    ? const SizedBox.shrink()
                    : Image.network(
                        image,
                        fit: BoxFit.cover,
                        cacheWidth: 120,
                        errorBuilder: (context, error, stackTrace) =>
                            const SizedBox.shrink(),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: DesignTokens.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product['price']?.toString() ?? 'Recent scan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: DesignTokens.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              DesignStatusBadge(status: status),
            ],
          ),
        ),
      ),
    );
  }
}
