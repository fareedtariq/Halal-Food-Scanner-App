import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../services/open_food_facts_search_service.dart';

class SearchController extends GetxController {
  SearchController({OpenFoodFactsSearchService? searchService})
    : _searchService = searchService ?? OpenFoodFactsSearchService();

  final OpenFoodFactsSearchService _searchService;
  var productList = <OpenFoodFactsProduct>[].obs;
  var isLoading = false.obs;
  var isLoadingMore = false.obs;
  var searchQuery = ''.obs;
  var errorMessage = ''.obs;

  var history = <String>[].obs;
  var isSearchActive = false.obs;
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
    scrollController = ScrollController();
    scrollController.addListener(_onScroll);

    searchFocusNode.addListener(() {
      isSearchActive.value = searchFocusNode.hasFocus;
    });

    _loadSearchHistory();
  }

  @override
  void onClose() {
    scrollController.dispose();
    textCtrl.dispose();
    searchFocusNode.dispose();
    super.onClose();
  }

  Future<void> _loadSearchHistory() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      history.assignAll(preferences.getStringList('recent_searches') ?? []);
    } catch (_) {
      Get.snackbar(
        'Search history unavailable',
        'Recent searches could not be loaded from this device.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void _onScroll() {
    if (scrollController.hasClients &&
        scrollController.position.pixels >=
            scrollController.position.maxScrollExtent - 400) {
      if (!isLoading.value && !isLoadingMore.value && _hasMoreData) {
        _loadNextPage();
      }
    }
  }

  void onSearchChanged(String val) {
    currentSearchText.value = val;
  }

  Future<void> searchAction(String query) async {
    final normalizedQuery = query.trim();
    if (normalizedQuery.isEmpty) return;
    searchFocusNode.unfocus();
    isSearchActive.value = false;

    // Update text states
    currentSearchText.value = normalizedQuery;
    textCtrl.text = normalizedQuery;

    if (!history.contains(normalizedQuery)) {
      history.insert(0, normalizedQuery);
      if (history.length > 10) history.removeLast();
    } else {
      history.remove(normalizedQuery);
      history.insert(0, normalizedQuery);
    }
    await _saveSearchHistory();

    _currentPage = 1;
    _hasMoreData = true;
    errorMessage.value = '';
    searchQuery.value = normalizedQuery;
    productList.clear();
    await _fetchProducts(normalizedQuery, isLoadMore: false);
  }

  void removeFromHistory(String item) {
    history.remove(item);
    _saveSearchHistory();
  }

  Future<void> _saveSearchHistory() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setStringList(
        'recent_searches',
        List<String>.from(history),
      );
    } catch (_) {
      Get.snackbar(
        'Search history unavailable',
        'Recent searches could not be updated on this device.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void _loadNextPage() {
    _currentPage++;
    _fetchProducts(searchQuery.value, isLoadMore: true);
  }

  Future<void> _fetchProducts(String query, {required bool isLoadMore}) async {
    if (isLoadMore) {
      isLoadingMore.value = true;
    } else {
      isLoading.value = true;
    }
    if (query.trim().isEmpty) {
      isLoading.value = false;
      isLoadingMore.value = false;
      return;
    }

    try {
      final products = await _searchService.search(
        query: query,
        page: _currentPage,
        pageSize: _pageSize,
      );
      if (products.isNotEmpty) {
        errorMessage.value = '';
        if (isLoadMore) {
          productList.addAll(products);
        } else {
          productList.assignAll(products);
        }
        _hasMoreData = products.length == _pageSize;
      } else {
        _hasMoreData = false;
        if (!isLoadMore) productList.clear();
      }
    } on OpenFoodFactsSearchException catch (error) {
      if (isLoadMore && _currentPage > 1) _currentPage--;
      errorMessage.value = error.message;
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }
}
