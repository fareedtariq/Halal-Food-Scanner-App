import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/design_tokens.dart';
import '../../../widgets/design/design_widgets.dart';
import '../../product/views/products_view.dart';
import '../../scanner/views/scanner_view.dart';
import '../controller/history_controller.dart';
import 'home_views.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, this.controller});

  final HistoryController? controller;

  @override
  Widget build(BuildContext context) {
    final HistoryController historyController =
        controller ?? Get.put<HistoryController>(HistoryController());
    return Scaffold(
      backgroundColor: DesignTokens.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const DesignPageHeader(title: 'History'),
                  const SizedBox(height: 10),
                  const Text(
                    'Saved on this phone only. Tap a product to open it.',
                    style: TextStyle(
                      fontSize: 13,
                      color: DesignTokens.mutedText,
                    ),
                  ),
                  const SizedBox(height: 11),
                ],
              ),
            ),
            Expanded(
              child: Obx(() {
                if (historyController.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: DesignTokens.forest,
                    ),
                  );
                }

                final items = historyController.groupedHistory.values
                    .expand((group) => group)
                    .toList();
                if (items.isEmpty) {
                  return const Center(
                    child: Text(
                      'No products scanned yet.',
                      style: TextStyle(color: DesignTokens.mutedText),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  itemCount: items.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) => _HistoryItemCard(
                    item: items[index],
                    onTap: items[index].barcode.isEmpty
                        ? null
                        : () => Get.to(
                            () => ProductDetailScreen(
                              barcode: items[index].barcode,
                            ),
                          ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
      bottomNavigationBar: DesignBottomNavigation(
        historySelected: true,
        onHome: _goHome,
        onScan: () => Get.to(() => const ScannerScreen()),
        onHistory: () {},
      ),
    );
  }

  void _goHome() {
    if (Get.key.currentState?.canPop() ?? false) {
      Get.back();
    } else {
      Get.offAll(() => HomeScreen());
    }
  }
}

class _HistoryItemCard extends StatelessWidget {
  const _HistoryItemCard({required this.item, required this.onTap});

  final HistoryItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    label: 'Open ${item.productName}',
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: DesignCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: DesignTokens.thumbnailPlaceholder,
                borderRadius: BorderRadius.circular(12),
              ),
              child: item.imageUrl.isEmpty
                  ? const SizedBox.shrink()
                  : Image.network(
                      item.imageUrl,
                      fit: BoxFit.cover,
                      cacheWidth: 96,
                      errorBuilder: (context, error, stackTrace) =>
                          const SizedBox.shrink(),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    item.productName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: DesignTokens.text,
                    ),
                  ),
                  Text(
                    item.brand.isEmpty ? 'Saved scan' : item.brand,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: DesignTokens.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            DesignStatusBadge(status: item.status),
          ],
        ),
      ),
    ),
  );
}
