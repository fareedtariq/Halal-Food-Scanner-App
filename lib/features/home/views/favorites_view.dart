import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../services/backend_api_service.dart';
import '../../../widgets/halal_lens_ui.dart';
import '../../authentication/controller/auth_flow_controller.dart';
import '../../authentication/controller/auth_flow_policy.dart';
import '../../product/views/products_view.dart';
import 'search_view.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  Future<List<Map<String, dynamic>>> _favorites = Future.value(const []);
  String? _loadedUserId;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) _loadForUser(user.uid);
  }

  Future<List<Map<String, dynamic>>> _loadForUser(String userId) {
    if (_loadedUserId != userId) {
      _loadedUserId = userId;
      _favorites = Get.find<BackendApiService>().getFavorites();
    }
    return _favorites;
  }

  Future<void> _refresh() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final request = Get.find<BackendApiService>().getFavorites();
    _loadedUserId = user.uid;
    setState(() => _favorites = request);
    await request;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HalalLensColors.background,
      appBar: AppBar(title: const Text('Favorites')),
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        initialData: FirebaseAuth.instance.currentUser,
        builder: (context, snapshot) {
          if (snapshot.data == null) {
            _loadedUserId = null;
            return EmptyStateWidget(
              icon: Icons.favorite_border_rounded,
              title: 'Sign in to view favorites',
              description:
                  'Your saved products are available with your account.',
              actionLabel: 'Sign in',
              onAction: () => AuthFlowController.requireAuthentication(
                const AuthFlowRequest(action: ProtectedAction.favorites),
              ),
            );
          }

          return FutureBuilder<List<Map<String, dynamic>>>(
            future: _loadForUser(snapshot.data!.uid),
            builder: (context, result) {
              if (result.connectionState == ConnectionState.waiting) {
                return const LoadingWidget(label: 'Loading favorites…');
              }
              if (result.hasError) {
                return EmptyStateWidget(
                  icon: Icons.cloud_off_rounded,
                  title: 'Favorites unavailable',
                  description: result.error is BackendApiException
                      ? (result.error as BackendApiException).message
                      : 'Could not load favorites. Check your connection and retry.',
                  actionLabel: 'Retry',
                  onAction: _refresh,
                );
              }

              final items = result.data ?? const [];
              if (items.isEmpty) {
                return EmptyStateWidget(
                  icon: Icons.favorite_border_rounded,
                  title: 'No favorites yet',
                  description:
                      'Save a product from its details to find it here.',
                  actionLabel: 'Explore products',
                  onAction: () => Get.to(() => const SearchScreen()),
                );
              }

              return RefreshIndicator(
                onRefresh: _refresh,
                color: HalalLensColors.primary,
                child: ListView.separated(
                  padding: const EdgeInsets.all(18),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final barcode = item['barcode']?.toString() ?? '';
                    final classification =
                        item['classification']?.toString() ?? 'not_verified';
                    return ProductCard(
                      name:
                          item['productName']?.toString() ??
                          item['product_name']?.toString() ??
                          'Unknown product',
                      brand:
                          item['brand']?.toString() ??
                          item['brands']?.toString() ??
                          '',
                      imageUrl:
                          item['imageUrl']?.toString() ??
                          item['image_url']?.toString() ??
                          '',
                      status: classification,
                      statusLabel: _statusLabel(classification),
                      supportingText: barcode.isEmpty
                          ? 'Saved product'
                          : 'Barcode $barcode',
                      onTap: barcode.isEmpty
                          ? null
                          : () => Get.to(
                              () => ProductDetailScreen(barcode: barcode),
                            ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _statusLabel(String classification) {
    switch (classification.trim().toLowerCase().replaceAll(' ', '_')) {
      case 'labelled_halal':
        return 'Labelled halal';
      case 'haram':
        return 'Haram';
      case 'doubtful':
      case 'mushbooh':
        return 'Doubtful';
      default:
        return 'Not verified';
    }
  }
}
