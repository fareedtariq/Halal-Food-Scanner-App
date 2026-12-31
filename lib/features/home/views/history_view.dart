import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../widgets/halal_lens_ui.dart';
import '../../product/views/products_view.dart';
import '../controller/home_controller.dart';
import '../controller/history_controller.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _statusFilter = 'all';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HistoryController());

    return Scaffold(
      backgroundColor: HalalLensColors.background,
      appBar: AppBar(
        backgroundColor: HalalLensColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: Get.back,
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text(
          'Scan history',
          style: TextStyle(
            color: HalalLensColors.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => _showClearDialog(context, controller),
            tooltip: 'Clear history',
            icon: const Icon(
              Icons.delete_sweep_outlined,
              color: HalalLensColors.error,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
              child: SearchBarWidget(
                controller: _searchController,
                hintText: 'Search scanned products',
                onChanged: (value) => setState(() => _query = value.trim()),
                onClear: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
              ),
            ),
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                children: [
                  _buildFilterChip('All', 'all'),
                  _buildFilterChip('Labelled halal', 'labelled_halal'),
                  _buildFilterChip('Haram', 'haram'),
                  _buildFilterChip('Doubtful', 'doubtful'),
                  _buildFilterChip('Not verified', 'not_verified'),
                ],
              ),
            ),
            Obx(
              () => controller.syncError.value.isEmpty
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
                      child: Text(
                        'Showing saved scans; account sync is unavailable: ${controller.syncError.value}',
                        style: const TextStyle(
                          color: HalalLensColors.warning,
                          fontSize: 12,
                        ),
                      ),
                    ),
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const LoadingWidget(label: 'Loading your scans…');
                }

                final filteredGroups = <String, List<HistoryItem>>{};
                for (final entry in controller.groupedHistory.entries) {
                  final matchingItems = entry.value.where((item) {
                    final query = _query.toLowerCase();
                    final matchesQuery =
                        query.isEmpty ||
                        item.productName.toLowerCase().contains(query) ||
                        item.brand.toLowerCase().contains(query) ||
                        item.barcode.toLowerCase().contains(query);
                    return matchesQuery &&
                        (_statusFilter == 'all' ||
                            item.classification == _statusFilter);
                  }).toList();
                  if (matchingItems.isNotEmpty) {
                    filteredGroups[entry.key] = matchingItems;
                  }
                }

                if (filteredGroups.isEmpty) {
                  if (_query.isNotEmpty ||
                      controller.groupedHistory.isNotEmpty) {
                    return const EmptyStateWidget(
                      icon: Icons.search_off_rounded,
                      title: 'No matching scans',
                      description:
                          'Try another product name, brand, or barcode.',
                    );
                  }
                  return EmptyStateWidget(
                    icon: Icons.qr_code_scanner_rounded,
                    title: 'No products scanned yet',
                    description:
                        'Your recently scanned products will be saved here on this device.',
                    actionLabel: 'Scan your first product',
                    onAction: () => Get.find<HomeController>().scanAction(),
                  );
                }

                return ListView(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                  children: [
                    for (final entry in filteredGroups.entries) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(2, 14, 2, 10),
                        child: Text(
                          entry.key,
                          style: const TextStyle(
                            color: HalalLensColors.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      for (final item in entry.value)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _buildHistoryCard(item),
                        ),
                    ],
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final selected = _statusFilter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() => _statusFilter = value),
        backgroundColor: Colors.white,
        selectedColor: const Color(0xFFE5F3E9),
        checkmarkColor: HalalLensColors.primary,
        side: BorderSide(
          color: selected ? HalalLensColors.primary : HalalLensColors.border,
        ),
        labelStyle: TextStyle(
          color: selected ? HalalLensColors.primary : HalalLensColors.neutral,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        showCheckmark: false,
      ),
    );
  }

  Widget _buildHistoryCard(HistoryItem item) {
    final scanDate = DateFormat('MMM d, h:mm a').format(item.scanDate);
    final supportingText = item.nutriScore.isEmpty
        ? scanDate
        : '$scanDate · Nutri-Score ${item.nutriScore.toUpperCase()}';
    return ProductCard(
      name: item.productName,
      brand: item.brand,
      imageUrl: item.imageUrl,
      status: item.classification,
      nutritionGrade: item.nutriScore,
      supportingText: supportingText,
      onTap: item.barcode.isEmpty
          ? null
          : () => Get.to(() => ProductDetailScreen(barcode: item.barcode)),
    );
  }

  void _showClearDialog(BuildContext context, HistoryController controller) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Clear History"),
        content: const Text(
          "Are you sure you want to delete all scan history?",
        ),
        actionsPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 15,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            style: TextButton.styleFrom(foregroundColor: Colors.grey),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              controller.clearHistory();
              Get.back();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[400],
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text("Clear All"),
          ),
        ],
      ),
    );
  }
}
