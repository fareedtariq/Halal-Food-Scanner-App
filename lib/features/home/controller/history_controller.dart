import 'dart:convert';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:openfoodfacts/openfoodfacts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../../../services/backend_api_service.dart';

class HistoryController extends GetxController {
  var groupedHistory = <String, List<HistoryItem>>{}.obs;
  var isLoading = true.obs;
  var syncError = ''.obs;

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
      var items = <HistoryItem>[];

      if (historyJson != null) {
        final List<dynamic> decoded = jsonDecode(historyJson);
        items = decoded.map((item) => HistoryItem.fromJson(item)).toList();
      }

      if (FirebaseAuth.instance.currentUser != null) {
        try {
          final remote = await Get.find<BackendApiService>().getHistory();
          final byBarcode = {
            for (final item in items)
              if (item.barcode.isNotEmpty) item.barcode: item,
          };
          for (final rawScan in remote) {
            final item = HistoryItem.fromApiJson(rawScan);
            if (item.barcode.isNotEmpty) byBarcode[item.barcode] = item;
          }
          items = byBarcode.values.toList()
            ..sort((left, right) => right.scanDate.compareTo(left.scanDate));
          await prefs.setString(
            _storageKey,
            jsonEncode(items.map((item) => item.toJson()).toList()),
          );
          syncError.value = '';
        } on BackendApiException catch (error) {
          syncError.value = error.message;
        }
      }
      _groupItemsByDate(items.reversed.toList());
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
    String classification = 'not_verified',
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
        classification: classification,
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

  Future<int> uploadGuestHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getString(_storageKey);
    if (historyJson == null || historyJson.isEmpty) return 0;
    final decoded = jsonDecode(historyJson);
    if (decoded is! List) {
      throw const FormatException('Stored scan history is not a list.');
    }
    final items = decoded
        .whereType<Map>()
        .map((item) => HistoryItem.fromJson(Map<String, dynamic>.from(item)))
        .map((item) => item.toApiJson())
        .toList();
    return Get.find<BackendApiService>().syncGuestHistory(items);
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
    if (FirebaseAuth.instance.currentUser != null) {
      try {
        await Get.find<BackendApiService>().clearHistory();
        syncError.value = '';
      } on BackendApiException catch (error) {
        syncError.value = error.message;
        Get.snackbar('Account history not cleared', error.message);
      }
    }
    await prefs.remove(_storageKey);
    groupedHistory.clear();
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
  final String classification;

  HistoryItem({
    required this.barcode,
    required this.productName,
    required this.brand,
    required this.imageUrl,
    required this.nutriScore,
    required this.scanDate,
    this.classification = 'not_verified',
  });

  Map<String, dynamic> toJson() => {
    'barcode': barcode,
    'productName': productName,
    'brand': brand,
    'imageUrl': imageUrl,
    'nutriScore': nutriScore,
    'scanDate': scanDate.toIso8601String(),
    'classification': classification,
  };

  Map<String, dynamic> toApiJson() => {
    'barcode': barcode,
    'productName': productName,
    'brand': brand,
    'imageUrl': imageUrl,
    'nutriScore': nutriScore,
    'classification': classification,
    'scanDate': scanDate.toIso8601String(),
  };

  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    return HistoryItem(
      barcode: json['barcode'] ?? '',
      productName: json['productName'] ?? 'Unknown',
      brand: json['brand'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      nutriScore: json['nutriScore'] ?? '',
      scanDate: DateTime.parse(json['scanDate']),
      classification: json['classification'] ?? 'not_verified',
    );
  }

  factory HistoryItem.fromApiJson(Map<String, dynamic> json) {
    final scanDate =
        DateTime.tryParse(
          json['scannedAt']?.toString() ?? json['scanDate']?.toString() ?? '',
        ) ??
        DateTime.now();
    return HistoryItem(
      barcode: json['barcode']?.toString() ?? '',
      productName: json['productName']?.toString() ?? 'Unknown product',
      brand: json['brand']?.toString() ?? '',
      imageUrl: json['imageUrl']?.toString() ?? '',
      nutriScore: json['nutriScore']?.toString() ?? '',
      scanDate: scanDate,
      classification: json['classification']?.toString() ?? 'not_verified',
    );
  }
}
