import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:openfoodfacts/openfoodfacts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SearchController extends GetxController {
  SearchController({this.loadPopularProducts = true});

  final bool loadPopularProducts;

  // --- State ---
  var productList = <Product>[].obs;
  var isLoading = false.obs;
  var isLoadingMore = false.obs;
  var searchQuery = ''.obs;

  // --- New: Suggestions & History State ---
  var history = <String>[].obs;
  var suggestions = <String>[].obs;
  var isSearchActive = false.obs;
  var isSuggestionsLoading = false.obs;

  // FIX 1: Add this variable to track text input for the "X" button
  var currentSearchText = ''.obs;

  // --- Pagination ---
  int _currentPage = 1;
  static const int _pageSize = 20;
  bool _hasMoreData = true;

  // --- Controllers ---
  final TextEditingController textCtrl = TextEditingController();
  late ScrollController scrollController;
  final FocusNode searchFocusNode = FocusNode();
  @override
  void onInit() {
    super.onInit();
    OpenFoodAPIConfiguration.userAgent = UserAgent(
      name: 'HalalScans',
      version: '1.0.0',
    );
    scrollController = ScrollController();
    scrollController.addListener(_onScroll);

    searchFocusNode.addListener(() {
      isSearchActive.value = searchFocusNode.hasFocus;
    });

    if (loadPopularProducts) fetchInitialProducts();
  }

  @override
  void onClose() {
    scrollController.dispose();
    textCtrl.dispose();
    searchFocusNode.dispose();
    super.onClose();
  }

  void _onScroll() {
    if (scrollController.hasClients &&
        scrollController.position.maxScrollExtent > 0 &&
        scrollController.position.pixels >=
            scrollController.position.maxScrollExtent - 400) {
      if (!isLoading.value && !isLoadingMore.value && _hasMoreData) {
        _loadNextPage();
      }
    }
  }

  void onSearchChanged(String val) {
    currentSearchText.value = val;
    if (val.trim().isEmpty) suggestions.clear();
  }

  void searchAction(String query) {
    if (query.trim().isEmpty) return;
    searchFocusNode.unfocus();
    isSearchActive.value = false;

    // Update text states
    currentSearchText.value = query;
    textCtrl.text = query;

    if (!history.contains(query)) {
      history.insert(0, query);
      if (history.length > 10) history.removeLast();
    } else {
      history.remove(query);
      history.insert(0, query);
    }

    _currentPage = 1;
    _hasMoreData = true;
    searchQuery.value = query;
    productList.clear();
    _fetchProducts(query, isLoadMore: false);
  }

  void removeFromHistory(String item) {
    history.remove(item);
  }

  void _loadNextPage() {
    _currentPage++;
    _fetchProducts(searchQuery.value, isLoadMore: true);
  }

  Future<void> fetchInitialProducts() async {
    searchQuery.value = '';
    currentSearchText.value = ''; // Reset
    _currentPage = 1;
    _hasMoreData = true;
    productList.clear();
    _fetchProducts('', isLoadMore: false);
  }

  Future<void> _fetchProducts(String query, {required bool isLoadMore}) async {
    if (isLoadMore) {
      isLoadingMore.value = true;
    } else {
      isLoading.value = true;
    }

    try {
      ProductSearchQueryConfiguration configuration =
          ProductSearchQueryConfiguration(
            parametersList: [
              if (query.isNotEmpty) SearchTerms(terms: [query]),
              PageSize(size: _pageSize),
              PageNumber(page: _currentPage),
              const SortBy(option: SortOption.POPULARITY),
            ],
            language: OpenFoodFactsLanguage.ENGLISH,
            fields: [
              ProductField.NAME,
              ProductField.BRANDS,
              ProductField.QUANTITY,
              ProductField.IMAGE_FRONT_SMALL_URL,
              ProductField.IMAGE_FRONT_URL,
              ProductField.NUTRISCORE,
              ProductField.NOVA_GROUP,
              ProductField.BARCODE,
            ],
            version: ProductQueryVersion.v3,
          );

      SearchResult result = await OpenFoodAPIClient.searchProducts(
        null,
        configuration,
      );

      if (result.products != null && result.products!.isNotEmpty) {
        await _writeSearchCache(query, _currentPage, result.products!);
        if (isLoadMore) {
          productList.addAll(result.products!);
        } else {
          productList.assignAll(result.products!);
        }
      } else {
        _hasMoreData = false;
      }
    } catch (_) {
      final cached = await _readSearchCache(query, _currentPage);
      if (cached.isNotEmpty) {
        if (isLoadMore) {
          productList.addAll(cached);
        } else {
          productList.assignAll(cached);
        }
      } else if (!isLoadMore) {
        Get.snackbar(
          'Search unavailable',
          'Check your connection and try again.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  String _searchCacheKey(String query, int page) {
    final normalized = query.trim().toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]+'),
      '_',
    );
    return 'off_search_${normalized}_$page';
  }

  Future<void> _writeSearchCache(
    String query,
    int page,
    List<Product> products,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _searchCacheKey(query, page),
      jsonEncode({
        'cachedAt': DateTime.now().millisecondsSinceEpoch,
        'products': products.map((product) => product.toJson()).toList(),
      }),
    );
  }

  Future<List<Product>> _readSearchCache(String query, int page) async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_searchCacheKey(query, page));
    if (encoded == null || encoded.isEmpty) return [];
    try {
      final decoded = jsonDecode(encoded);
      if (decoded is! Map<String, dynamic>) return [];
      final cachedAt = decoded['cachedAt'];
      final timestamp = cachedAt is int ? cachedAt : null;
      if (timestamp != null) {
        final age = DateTime.now().difference(
          DateTime.fromMillisecondsSinceEpoch(timestamp),
        );
        if (age > const Duration(hours: 24)) return [];
      }
      final rawProducts = decoded['products'];
      if (rawProducts is! List) return [];
      return rawProducts
          .whereType<Map>()
          .map((item) => Product.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } on FormatException {
      return [];
    }
  }
}
