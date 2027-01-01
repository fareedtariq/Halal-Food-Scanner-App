import 'dart:convert';
import 'package:get/get.dart';
import 'package:openfoodfacts/openfoodfacts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class HistoryController extends GetxController {
  var groupedHistory = <String, List<HistoryItem>>{}.obs;
  var isLoading = true.obs;

  // 🔥 CHANGED KEY: Using v3 to ignore old broken data
  final String _storageKey = 'scan_history_v3';

  @override
  void onInit() {
    super.onInit();
    loadHistory();
  }

  // --- 1. Load Data ---
  Future<void> loadHistory() async {
    isLoading.value = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? historyJson = prefs.getString(_storageKey);

      if (historyJson != null) {
        final List<dynamic> decoded = jsonDecode(historyJson);
        final List<HistoryItem> items = decoded
            .map((item) => HistoryItem.fromJson(item))
            .toList()
            .reversed
            .toList();

        _groupItemsByDate(items);
      }
    } catch (e) {
      print("❌ Error loading history: $e");
      // Optional: Clear bad data if it keeps failing
      // clearHistory();
    } finally {
      isLoading.value = false;
    }
  }

  // --- 2. Add Item ---
  Future<void> addToHistory(
    Product product, {
    String status = 'unknown',
  }) async {
    print("💾 Saving to History...");

    try {
      final prefs = await SharedPreferences.getInstance();

      // Get current list
      final String? historyJson = prefs.getString(_storageKey);
      List<HistoryItem> currentList = [];

      if (historyJson != null) {
        final List<dynamic> decoded = jsonDecode(historyJson);
        currentList = decoded
            .map((item) => HistoryItem.fromJson(item))
            .toList();
      }

      // Remove duplicates
      if (product.barcode != null) {
        currentList.removeWhere((item) => item.barcode == product.barcode);
      }

      // Create SIMPLE item
      final newItem = HistoryItem(
        barcode: product.barcode ?? '',
        productName: product.productName ?? 'Unknown Product',
        brand: product.brands ?? '',
        imageUrl: product.imageFrontSmallUrl ?? product.imageFrontUrl ?? '',
        nutriScore: product.nutriscore ?? '',
        scanDate: DateTime.now(),
        status: status,
      );

      // Add & Save
      currentList.add(newItem);
      final encoded = jsonEncode(currentList.map((e) => e.toJson()).toList());
      await prefs.setString(_storageKey, encoded);

      print("✅ History Saved: ${newItem.productName}");
      await loadHistory();
    } catch (e) {
      print("❌ Failed to save history: $e");
    }
  }

  // --- Helper to Group Items ---
  void _groupItemsByDate(List<HistoryItem> historyItems) {
    final Map<String, List<HistoryItem>> groups = {};
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    for (var item in historyItems) {
      final date = item.scanDate;
      final itemDate = DateTime(date.year, date.month, date.day);

      String key;
      if (itemDate == today) {
        key = "Today";
      } else if (itemDate == yesterday) {
        key = "Yesterday";
      } else {
        key = DateFormat('MMMM d, y').format(date);
      }

      if (groups[key] == null) groups[key] = [];
      groups[key]!.add(item);
    }
    groupedHistory.value = groups;
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    groupedHistory.clear();
    loadHistory();
  }
}

// --- SIMPLIFIED MODEL ---
class HistoryItem {
  final String barcode;
  final String productName;
  final String brand;
  final String imageUrl;
  final String nutriScore;
  final DateTime scanDate;
  final String status;

  HistoryItem({
    required this.barcode,
    required this.productName,
    required this.brand,
    required this.imageUrl,
    required this.nutriScore,
    required this.scanDate,
    this.status = 'unknown',
  });

  Map<String, dynamic> toJson() => {
    'barcode': barcode,
    'productName': productName,
    'brand': brand,
    'imageUrl': imageUrl,
    'nutriScore': nutriScore,
    'scanDate': scanDate.toIso8601String(),
    'status': status,
  };

  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    return HistoryItem(
      barcode: json['barcode'] ?? '',
      productName: json['productName'] ?? 'Unknown',
      brand: json['brand'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      nutriScore: json['nutriScore'] ?? '',
      scanDate: DateTime.parse(json['scanDate']),
      status: json['status'] ?? 'unknown',
    );
  }
}
