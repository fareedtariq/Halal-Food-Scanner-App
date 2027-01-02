import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/design_tokens.dart';
import '../../../widgets/design/design_widgets.dart';
import '../../authentication/controller/auth_flow_controller.dart';
import '../../authentication/controller/auth_flow_policy.dart';
import '../controller/favorites_controller.dart';
import 'products_view.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key, this.isAuthenticated, this.controller});

  final bool? isAuthenticated;
  final FavoritesController? controller;

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  bool _authRedirectStarted = false;

  @override
  Widget build(BuildContext context) {
    final authenticated =
        widget.isAuthenticated ?? FirebaseAuth.instance.currentUser != null;
    if (!authenticated) {
      if (!_authRedirectStarted) {
        _authRedirectStarted = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          AuthFlowController.requireAuthentication(
            const AuthFlowRequest(action: ProtectedAction.favorites),
          );
        });
      }
      return const Scaffold(backgroundColor: DesignTokens.background);
    }

    final FavoritesController favorites =
        widget.controller ??
        (Get.isRegistered<FavoritesController>()
            ? Get.find<FavoritesController>()
            : Get.put<FavoritesController>(
                FavoritesController(),
                permanent: true,
              ));

    return Scaffold(
      backgroundColor: DesignTokens.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 23, 20, 17),
              child: DesignPageHeader(title: 'Favorites'),
            ),
            Expanded(
              child: Obx(() {
                if (favorites.products.isEmpty) {
                  return const Center(
                    child: Text(
                      'No saved products yet.',
                      style: TextStyle(color: DesignTokens.mutedText),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: favorites.products.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, index) =>
                      _FavoriteCard(product: favorites.products[index]),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  const _FavoriteCard({required this.product});

  final Map<String, dynamic> product;

  @override
  Widget build(BuildContext context) {
    final name = product['product_name']?.toString() ?? 'Unknown product';
    final image =
        product['image_front_small_url']?.toString() ??
        product['image_front_url']?.toString() ??
        '';
    final barcode = product['barcode']?.toString() ?? '';

    return InkWell(
      onTap: barcode.isEmpty
          ? null
          : () => Get.to(
              () => ProductDetailScreen(
                barcode: barcode,
                initialProduct: product,
              ),
            ),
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
                color: DesignTokens.placeholder,
                borderRadius: BorderRadius.circular(10),
              ),
              child: image.isEmpty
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
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: DesignTokens.text,
                    ),
                  ),
                  const Text(
                    'Saved product',
                    style: TextStyle(
                      fontSize: 12,
                      color: DesignTokens.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            DesignStatusBadge(
              status: product['status']?.toString() ?? 'unknown',
            ),
          ],
        ),
      ),
    );
  }
}
