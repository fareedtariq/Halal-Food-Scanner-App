import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:openfoodfacts/openfoodfacts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../utils/constants/design_tokens.dart';
import '../../../widgets/design/design_widgets.dart';
import '../../product/views/products_view.dart';
import '../../product/controller/product_status_classifier.dart';
import '../controller/search_controller.dart' as c;

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key, this.controller});

  final c.SearchController? controller;

  @override
  Widget build(BuildContext context) {
    final c.SearchController searchController =
        controller ?? Get.put<c.SearchController>(c.SearchController());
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
                  const DesignPageHeader(title: 'Search'),
                  const SizedBox(height: 12),
                  _searchField(searchController),
                  const SizedBox(height: 11),
                  InkWell(
                    onTap: () async {
                      final uri = Uri.https('world.openfoodfacts.org', '/');
                      await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );
                    },
                    child: const Text(
                      'Results from Open Food Facts',
                      style: TextStyle(
                        fontSize: 13,
                        color: DesignTokens.mutedText,
                      ),
                    ),
                  ),
                  const SizedBox(height: 9),
                ],
              ),
            ),
            Expanded(
              child: Obx(() {
                if (searchController.isLoading.value &&
                    searchController.productList.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: DesignTokens.forest,
                    ),
                  );
                }
                if (searchController.productList.isEmpty) {
                  return const Center(
                    child: Text(
                      'No products found.',
                      style: TextStyle(color: DesignTokens.mutedText),
                    ),
                  );
                }
                return ListView.separated(
                  controller: searchController.scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  itemCount:
                      searchController.productList.length +
                      (searchController.isLoadingMore.value ? 1 : 0),
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    if (index >= searchController.productList.length) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: DesignTokens.forest,
                          ),
                        ),
                      );
                    }
                    return _SearchResultCard(
                      product: searchController.productList[index],
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _searchField(c.SearchController controller) => Container(
    height: 58,
    padding: const EdgeInsets.symmetric(horizontal: 18),
    decoration: BoxDecoration(
      color: DesignTokens.card,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: DesignTokens.forest, width: 2),
    ),
    child: Row(
      children: [
        const DesignIcon(
          'assets/design/icons/search.svg',
          size: 20,
          color: DesignTokens.forest,
        ),
        const SizedBox(width: 13),
        Expanded(
          child: TextField(
            controller: controller.textCtrl,
            focusNode: controller.searchFocusNode,
            textInputAction: TextInputAction.search,
            onChanged: controller.onSearchChanged,
            onSubmitted: controller.searchAction,
            textAlignVertical: TextAlignVertical.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: DesignTokens.text,
            ),
            decoration: const InputDecoration(
              hintText: 'Search by product name',
              hintStyle: TextStyle(color: DesignTokens.mutedText),
              border: InputBorder.none,
              isCollapsed: true,
            ),
          ),
        ),
      ],
    ),
  );
}

class _SearchResultCard extends StatelessWidget {
  const _SearchResultCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final name = product.productName?.trim().isNotEmpty == true
        ? product.productName!.trim()
        : 'Unknown product';
    final subtitle = [
      product.brands?.trim(),
      product.quantity?.trim(),
    ].whereType<String>().where((text) => text.isNotEmpty).join(' · ');
    final barcode = product.barcode ?? '';
    final image = product.imageFrontSmallUrl ?? product.imageFrontUrl;
    final status = ProductStatusClassifier.displayLabel(
      product.toJson().cast<String, dynamic>(),
    );

    return Semantics(
      button: barcode.isNotEmpty,
      label: 'Open $name, $status',
      child: InkWell(
        onTap: barcode.isEmpty
            ? null
            : () => Get.to(
                () => ProductDetailScreen(
                  barcode: barcode,
                  initialProduct: product.toJson(),
                ),
              ),
        borderRadius: BorderRadius.circular(16),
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
                child: image == null || image.isEmpty
                    ? const SizedBox.shrink()
                    : Image.network(
                        image,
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
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: DesignTokens.text,
                      ),
                    ),
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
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
              DesignStatusBadge(status: status),
            ],
          ),
        ),
      ),
    );
  }
}
