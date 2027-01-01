import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:openfoodfacts/openfoodfacts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../controller/search_controller.dart' as c;

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(c.SearchController());

    // --- Responsive Utils ---
    final screenWidth = MediaQuery.of(context).size.width;
    const baseWidth = 440.0;
    double sw(double w) => w * screenWidth / baseWidth;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: Column(
          children: [
            // --- 1. Header ---
            Container(
              padding: EdgeInsets.fromLTRB(sw(24), sw(20), sw(24), sw(20)),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 15,
                      offset: const Offset(0, 5)
                  ),
                ],
              ),
              child: Column(
                children: [
                  // --- Header Row ---
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back_rounded, size: 20),
                          color: Colors.black,
                          onPressed: () => Get.back(),
                          tooltip: 'Back',
                        ),
                      ),
                      SizedBox(width: sw(16)),
                      Text(
                        "Discover Foods",
                        style: TextStyle(
                          fontSize: sw(24),
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: sw(20)),

                  // --- UPDATED Search Bar ---
                  TextField(
                    controller: controller.textCtrl,
                    focusNode: controller.searchFocusNode, // Added FocusNode
                    textInputAction: TextInputAction.search,
                    onSubmitted: (val) => controller.searchAction(val),
                    onChanged: (val) => controller.onSearchChanged(val), // Added onChanged
                    decoration: InputDecoration(
                      hintText: "Search brands, products...",
                      hintStyle: TextStyle(color: Colors.grey[400], fontSize: sw(14)),
                      filled: true,
                      fillColor: const Color(0xFFF5F6F8),
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      // Clear button functionality added
                      suffixIcon: Obx(() => controller.currentSearchText.value.isNotEmpty // FIX: Use observable variable
                          ? IconButton(
                        icon: const Icon(Icons.close, color: Colors.grey, size: 20),
                        onPressed: () {
                          controller.textCtrl.clear();
                          controller.onSearchChanged(''); // Clear the observable manually
                          controller.searchFocusNode.requestFocus(); // Keep keyboard open
                        },
                      )
                          : Container(
                        margin: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2E8B57),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_forward, color: Colors.white, size: 20),
                          onPressed: () => controller.searchAction(controller.textCtrl.text),
                        ),
                      )
                      ),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none
                      ),
                      contentPadding: EdgeInsets.symmetric(horizontal: sw(16), vertical: sw(14)),
                    ),
                  ),
                  SizedBox(height: sw(10)),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () async {
                        final uri = Uri.https('world.openfoodfacts.org', '/');
                        await launchUrl(uri, mode: LaunchMode.externalApplication);
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.green.shade700,
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Data by Open Food Facts under ODbL',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // --- 2. Content Area (Switches between Grid and Suggestions) ---
            Expanded(
              child: Obx(() {
                // CASE A: Search Bar is Active (Focused)
                if (controller.isSearchActive.value) {
                  return _buildSuggestionsOrHistory(controller, sw);
                }

                // CASE B: Standard Product Grid (Your existing code)
                if (controller.isLoading.value && controller.productList.isEmpty) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF2E8B57)));
                }

                if (controller.productList.isEmpty) {
                  return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.search_off, size: 60, color: Colors.grey[300]),
                    const SizedBox(height: 10),
                    Text("No products found", style: TextStyle(color: Colors.grey[500]))
                  ]));
                }

                return Stack(
                  children: [
                    GridView.builder(
                      controller: controller.scrollController,
                      padding: EdgeInsets.all(sw(16)),
                      itemCount: controller.productList.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.75,
                        crossAxisSpacing: sw(14),
                        mainAxisSpacing: sw(14),
                      ),
                      itemBuilder: (context, index) {
                        return _buildProductCard(controller.productList[index], sw);
                      },
                    ),

                    if (controller.isLoadingMore.value)
                      Positioned(
                        bottom: 20, left: 0, right: 0,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(blurRadius: 10, color: Colors.black12)]),
                            child: const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF2E8B57))),
                          ),
                        ),
                      ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // --- NEW: Suggestion / History Widget ---
  Widget _buildSuggestionsOrHistory(c.SearchController controller, double Function(double) sw) {
    bool isTyping = controller.textCtrl.text.isNotEmpty;

    // If typing but loading suggestions
    if (isTyping && controller.isSuggestionsLoading.value) {
      return const Center(child: CircularProgressIndicator(color: Colors.grey));
    }

    // Decide which list to show
    List<String> dataList = isTyping ? controller.suggestions : controller.history;
    String headerTitle = isTyping ? "Suggestions" : "Recent Searches";
    IconData itemIcon = isTyping ? Icons.search : Icons.history;

    return Container(
      color: Colors.white, // Covers the grid
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(sw(24), sw(16), sw(24), sw(8)),
            child: Text(
              headerTitle,
              style: TextStyle(fontSize: sw(14), fontWeight: FontWeight.bold, color: Colors.grey[600]),
            ),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: dataList.length,
              separatorBuilder: (c, i) => Divider(height: 1, indent: sw(20), endIndent: sw(20), color: Colors.grey[100]),
              itemBuilder: (context, index) {
                final item = dataList[index];
                return ListTile(
                  contentPadding: EdgeInsets.symmetric(horizontal: sw(24)),
                  leading: Icon(itemIcon, color: Colors.grey[400], size: 20),
                  title: Text(item, style: TextStyle(fontSize: sw(15), color: const Color(0xFF2D3142))),
                  trailing: !isTyping
                      ? IconButton( // Delete button only for History
                    icon: const Icon(Icons.close, size: 18, color: Colors.grey),
                    onPressed: () => controller.removeFromHistory(item),
                  )
                      : const Icon(Icons.north_west, size: 16, color: Colors.grey),
                  onTap: () {
                    // Fill text and search
                    controller.textCtrl.text = item;
                    controller.searchAction(item);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // --- 3. Product Card (Unchanged) ---
  Widget _buildProductCard(Product product, double Function(double) sw) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 5,
            child: Container(
              padding: EdgeInsets.all(sw(12)),
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: (product.imageFrontSmallUrl != null || product.imageFrontUrl != null)
                  ? Image.network(
                product.imageFrontSmallUrl ?? product.imageFrontUrl!,
                fit: BoxFit.contain,
                errorBuilder: (c, e, s) => Icon(Icons.broken_image_outlined, color: Colors.grey[300], size: 40),
              )
                  : Icon(Icons.image_not_supported_outlined, color: Colors.grey[300], size: 40),
            ),
          ),
          Expanded(
            flex: 3,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: sw(10)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    product.productName ?? 'Unknown Product',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: sw(13), fontWeight: FontWeight.bold, color: const Color(0xFF2D3142), height: 1.2),
                  ),
                  SizedBox(height: sw(4)),
                  Text(
                    product.brands ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: sw(11), color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(sw(8), 0, sw(8), sw(12)),
            child: Center(
              child: FractionallySizedBox(
                widthFactor: 0.6,
                child: _buildNutriScoreGraphic(product.nutriscore, sw),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Custom Nutri-Score Widget (Unchanged) ---
  Widget _buildNutriScoreGraphic(String? score, double Function(double) sw) {
    final cleanScore = score?.toUpperCase() ?? '?';
    final colors = {
      'A': const Color(0xFF038141),
      'B': const Color(0xFF85BB2F),
      'C': const Color(0xFFFECB02),
      'D': const Color(0xFFEE8100),
      'E': const Color(0xFFE63E11),
    };

    return Container(
      padding: EdgeInsets.symmetric(vertical: sw(4), horizontal: sw(6)),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!, width: sw(1)),
        borderRadius: BorderRadius.circular(sw(8)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            child: Text(
              "NUTRI-SCORE",
              style: TextStyle(
                fontSize: sw(10),
                color: Colors.grey[600],
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(height: sw(2)),
          SizedBox(
            height: sw(22),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Row(
                  children: ['A', 'B', 'C', 'D', 'E'].map((letter) {
                    return Expanded(
                      child: Container(
                        height: sw(14),
                        color: colors[letter],
                      ),
                    );
                  }).toList(),
                ),
                Row(
                  children: ['A', 'B', 'C', 'D', 'E'].map((letter) {
                    final isSelected = cleanScore == letter;
                    return Expanded(
                      child: isSelected
                          ? Container(
                        height: sw(22),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colors[letter],
                          borderRadius: BorderRadius.circular(sw(4)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            )
                          ],
                        ),
                        child: Text(
                          letter,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: sw(16),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      )
                          : Container(
                        height: sw(14),
                        alignment: Alignment.center,
                        child: Text(
                          letter,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: sw(10),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}