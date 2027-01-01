import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/design_tokens.dart';
import '../../../widgets/design/design_widgets.dart';
import '../../home/views/home_views.dart';
import '../controller/product_controller.dart';
import 'favorites_view.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.barcode,
    this.initialProduct,
    this.controller,
  });

  final String barcode;
  final Map<String, dynamic>? initialProduct;
  final ProductController? controller;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late final ProductController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? Get.put(ProductController());
    if (widget.controller == null) {
      _controller.fetchProduct(
        widget.barcode,
        initialProduct: widget.initialProduct,
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: DesignTokens.background,
    body: SafeArea(
      child: Obx(() {
        if (_controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: DesignTokens.forest),
          );
        }
        if (_controller.productData.isEmpty) return _lookupUnavailable();
        return _productDetails();
      }),
    ),
  );

  Widget _productDetails() {
    final name =
        _controller.productData['product_name']?.toString().trim().isNotEmpty ==
            true
        ? _controller.productData['product_name'].toString().trim()
        : 'Unknown product';

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(20, 19, 20, 80),
          children: [
            Row(
              children: [
                const DesignBackButton(),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Product',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: DesignTokens.text,
                    ),
                  ),
                ),
                _favoriteButton(),
              ],
            ),
            const SizedBox(height: 17),
            _productImage(),
            const SizedBox(height: 16),
            Text(
              name,
              style: const TextStyle(
                fontSize: 24,
                height: 1.2,
                fontWeight: FontWeight.w700,
                color: DesignTokens.text,
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: DesignStatusBadge(status: _controller.displayStatus),
            ),
            const SizedBox(height: 5),
            const Text(
              'Label not checked by us.',
              style: TextStyle(fontSize: 13, color: DesignTokens.mutedText),
            ),
            const SizedBox(height: 15),
            DesignCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ingredients',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: DesignTokens.text,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _controller.ingredients,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.45,
                      color: DesignTokens.mutedText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 25,
          child: Obx(() {
            if (!_controller.isFavorite.value) return const SizedBox.shrink();
            return Semantics(
              liveRegion: true,
              child: Container(
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: DesignTokens.forest,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Text(
                      'Added to favorites.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () => Get.to(() => const FavoritesScreen()),
                      style: TextButton.styleFrom(
                        foregroundColor: DesignTokens.gold,
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'View all',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _productImage() {
    final image = _controller.productImageUrl;
    return Container(
      height: 220,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: DesignTokens.placeholder,
        borderRadius: BorderRadius.circular(20),
      ),
      alignment: Alignment.center,
      child: image.isEmpty
          ? const SizedBox.shrink()
          : Image.network(
              image,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.contain,
              cacheWidth: 900,
              errorBuilder: (context, error, stackTrace) =>
                  const SizedBox.shrink(),
            ),
    );
  }

  Widget _favoriteButton() => Obx(() {
    final selected = _controller.isFavorite.value;
    return Semantics(
      button: true,
      label: selected ? 'Remove from favorites' : 'Save to favorites',
      child: InkWell(
        onTap: _controller.toggleFavorite,
        customBorder: const CircleBorder(),
        child: Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(
            color: DesignTokens.forest,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: DesignIcon(
            selected
                ? 'assets/design/icons/heart-filled.svg'
                : 'assets/design/icons/heart-outline.svg',
            size: 24,
            color: DesignTokens.gold,
          ),
        ),
      ),
    );
  });

  Widget _lookupUnavailable() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const DesignBackButton(),
            const SizedBox(width: 12),
            const Text(
              'Product',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: DesignTokens.text,
              ),
            ),
            const Spacer(),
            _favoriteButton(),
          ],
        ),
        const Spacer(),
        Center(
          child: Column(
            children: [
              const Text(
                'Product details unavailable',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: DesignTokens.text,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _controller.lookupErrorMessage.value.isEmpty
                    ? 'This product was not found in Open Food Facts.'
                    : _controller.lookupErrorMessage.value,
                textAlign: TextAlign.center,
                style: const TextStyle(color: DesignTokens.mutedText),
              ),
            ],
          ),
        ),
        const Spacer(),
        DesignPrimaryButton(
          label: 'Back to home',
          onPressed: () => Get.offAll(() => HomeScreen()),
        ),
        const SizedBox(height: 20),
      ],
    ),
  );
}
