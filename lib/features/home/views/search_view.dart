import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:openfoodfacts/openfoodfacts.dart';
import '../../product/views/products_view.dart';
import '../controller/search_controller.dart' as c;
import '../../../widgets/halal_lens_ui.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(c.SearchController());

    // --- Responsive Utils ---
    final screenWidth = MediaQuery.of(context).size.width;
    const baseWidth = 440.0;
    double sw(double w) => w * screenWidth / baseWidth;

    return Scaffold(
      backgroundColor: HalalLensColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // --- 1. Header ---
            Container(
              padding: EdgeInsets.fromLTRB(sw(18), sw(12), sw(18), sw(20)),
              decoration: BoxDecoration(
                color: HalalLensColors.surface,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // --- Header Row ---
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back_rounded, size: 20),
                          color: Colors.black,
                          onPressed: () => Get.back(),
                          tooltip: 'Back',
                        ),
                      ),
                      SizedBox(width: sw(16)),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Explore products',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: HalalLensColors.textPrimary,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Search food products and brands',
                              style: TextStyle(
                                color: HalalLensColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: sw(16)),
                  Obx(() {
                    final hasSearchText =
                        controller.currentSearchText.value.isNotEmpty;
                    return SearchBarWidget(
                      controller: controller.textCtrl,
                      focusNode: controller.searchFocusNode,
                      hintText: 'Search brands or products',
                      onChanged: controller.onSearchChanged,
                      onSubmitted: controller.searchAction,
                      onClear: hasSearchText
                          ? () {
                              controller.textCtrl.clear();
                              controller.onSearchChanged('');
                              controller.searchFocusNode.requestFocus();
                            }
                          : null,
                    );
                  }),
                ],
              ),
            ),

            // --- 2. Content Area (Switches between Grid and Suggestions) ---
            Expanded(
              child: Obx(() {
                // CASE A: Search Bar is Active (Focused)
                if (controller.isSearchActive.value) {
                  return _buildSuggestionsOrHistory(controller, sw);
                }

                // CASE B: Standard Product Grid (Your existing code)
                if (controller.isLoading.value &&
                    controller.productList.isEmpty) {
                  return const LoadingWidget(label: 'Finding products…');
                }

                if (controller.productList.isEmpty) {
                  return const EmptyStateWidget(
                    icon: Icons.search_off_rounded,
                    title: 'No products found',
                    description:
                        'Try a different product name or brand to broaden your search.',
                  );
                }

                return Stack(
                  children: [
                    ListView.separated(
                      controller: controller.scrollController,
                      itemCount: controller.productList.length,
                      padding: EdgeInsets.fromLTRB(sw(18), sw(16), sw(18), 28),
                      separatorBuilder: (_, _) => SizedBox(height: sw(10)),
                      itemBuilder: (context, index) {
                        return _buildProductCard(controller.productList[index]);
                      },
                    ),

                    if (controller.isLoadingMore.value)
                      Positioned(
                        bottom: 16,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.all(11),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  blurRadius: 12,
                                  color: Colors.black12,
                                ),
                              ],
                            ),
                            child: const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: HalalLensColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // --- NEW: Suggestion / History Widget ---
  Widget _buildSuggestionsOrHistory(
    c.SearchController controller,
    double Function(double) sw,
  ) {
    bool isTyping = controller.textCtrl.text.isNotEmpty;

    if (isTyping && controller.isSuggestionsLoading.value) {
      return const LoadingWidget(label: 'Finding suggestions…');
    }

    List<String> dataList = isTyping
        ? controller.suggestions
        : controller.history;
    String headerTitle = isTyping ? "Suggestions" : "Recent searches";
    IconData itemIcon = isTyping ? Icons.search : Icons.history;

    if (dataList.isEmpty) {
      return EmptyStateWidget(
        icon: isTyping ? Icons.search_off_rounded : Icons.history_rounded,
        title: isTyping ? 'No suggestions yet' : 'No recent searches',
        description: isTyping
            ? 'Try another product or brand name.'
            : 'Your recent searches will appear here.',
      );
    }

    return Container(
      color: HalalLensColors.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(sw(20), sw(16), sw(20), sw(8)),
            child: Text(
              headerTitle,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: HalalLensColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: sw(18)),
              itemCount: dataList.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = dataList[index];
                return Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                    leading: Icon(
                      itemIcon,
                      color: HalalLensColors.primary,
                      size: 20,
                    ),
                    title: Text(
                      item,
                      style: const TextStyle(
                        fontSize: 14,
                        color: HalalLensColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: !isTyping
                        ? IconButton(
                            tooltip: 'Remove search',
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: HalalLensColors.neutral,
                            ),
                            onPressed: () => controller.removeFromHistory(item),
                          )
                        : const Icon(
                            Icons.north_west_rounded,
                            size: 16,
                            color: HalalLensColors.neutral,
                          ),
                    onTap: () {
                      controller.textCtrl.text = item;
                      controller.searchAction(item);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    final barcode = product.barcode?.toString() ?? '';
    return ProductCard(
      name: product.productName ?? 'Unknown product',
      brand: product.brands ?? '',
      imageUrl: product.imageFrontSmallUrl ?? product.imageFrontUrl ?? '',
      status: 'unknown',
      statusLabel: 'Tap to review',
      nutritionGrade: product.nutriscore,
      supportingText: 'Product details from Open Food Facts',
      onTap: barcode.isEmpty
          ? null
          : () => Get.to(() => ProductDetailScreen(barcode: barcode)),
    );
  }
}
