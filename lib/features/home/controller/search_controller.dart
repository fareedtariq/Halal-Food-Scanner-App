import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:openfoodfacts/openfoodfacts.dart';

class SearchController extends GetxController {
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
  Timer? _debounce;

  @override
  void onInit() {
    super.onInit();
    OpenFoodAPIConfiguration.userAgent = UserAgent(name: 'HalalScanner');
    scrollController = ScrollController();
    scrollController.addListener(_onScroll);

    searchFocusNode.addListener(() {
      isSearchActive.value = searchFocusNode.hasFocus;
    });

    fetchInitialProducts();
  }

  @override
  void onClose() {
    scrollController.dispose();
    textCtrl.dispose();
    searchFocusNode.dispose();
    _debounce?.cancel();
    super.onClose();
  }

  void _onScroll() {
    if (scrollController.hasClients && scrollController.position.pixels >= scrollController.position.maxScrollExtent - 400) {
      if (!isLoading.value && !isLoadingMore.value && _hasMoreData) {
        _loadNextPage();
      }
    }
  }

  void onSearchChanged(String val) {
    // FIX 1: Update the observable immediately so the UI (X button) updates
    currentSearchText.value = val;

    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (val.trim().isNotEmpty) {
        fetchSuggestions(val);
      } else {
        suggestions.clear();
      }
    });
  }

  Future<void> fetchSuggestions(String query) async {
    isSuggestionsLoading.value = true;
    try {
      // Using SearchProducts with limit 5 for suggestions (safer than TagType)
      ProductSearchQueryConfiguration configuration = ProductSearchQueryConfiguration(
        parametersList: [
          SearchTerms(terms: [query]),
          const PageSize(size: 5),
          const SortBy(option: SortOption.POPULARITY),
        ],
        language: OpenFoodFactsLanguage.ENGLISH,
        fields: [ProductField.NAME, ProductField.BRANDS],
        version: ProductQueryVersion.v3,
      );

      SearchResult result = await OpenFoodAPIClient.searchProducts(null, configuration);

      if (result.products != null) {
        suggestions.assignAll(result.products!.map((p) {
          String name = p.productName ?? '';
          String brand = p.brands ?? '';
          if (name.isNotEmpty && brand.isNotEmpty) return "$name ($brand)";
          return name.isNotEmpty ? name : brand;
        }).where((s) => s.isNotEmpty).toSet().toList());
      }
    } catch (e) {
      print("Error fetching suggestions: $e");
    } finally {
      isSuggestionsLoading.value = false;
    }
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
      ProductSearchQueryConfiguration configuration = ProductSearchQueryConfiguration(
        parametersList: [
          if (query.isNotEmpty) SearchTerms(terms: [query]),
          PageSize(size: _pageSize),
          PageNumber(page: _currentPage),
          const SortBy(option: SortOption.POPULARITY),
        ],
        language: OpenFoodFactsLanguage.ENGLISH,
        fields: [
          ProductField.NAME, ProductField.BRANDS, ProductField.QUANTITY,
          ProductField.IMAGE_FRONT_SMALL_URL, ProductField.IMAGE_FRONT_URL,
          ProductField.NUTRISCORE, ProductField.NOVA_GROUP, ProductField.BARCODE,
        ],
        version: ProductQueryVersion.v3,
      );

      SearchResult result = await OpenFoodAPIClient.searchProducts(null, configuration);

      if (result.products != null && result.products!.isNotEmpty) {
        if (isLoadMore) {
          productList.addAll(result.products!);
        } else {
          productList.assignAll(result.products!);
        }
      } else {
        _hasMoreData = false;
      }
    } catch (e) {
      print("Search Error: $e");
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }
}