import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controller/history_controller.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HistoryController());

    // --- Responsive Utils ---
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    const baseWidth = 440.0;
    const baseHeight = 956.0;

    double sw(double w) => w * screenWidth / baseWidth;
    double sh(double h) => h * screenHeight / baseHeight;

    // Modern Color Palette
    const kBgColor = Color(0xFFF4F6F8);
    const kPrimaryText = Color(0xFF1A1D1E);
    const kSecondaryText = Color(0xFF6C757D);
    const kAccentColor = Color(0xFF2E8B57);

    return Scaffold(
      backgroundColor: kBgColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // --- 1. Header ---
            Container(
              padding: EdgeInsets.fromLTRB(sw(24), sh(20), sw(24), sh(10)),
              color: kBgColor,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      // Custom Back Button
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
                          color: kPrimaryText,
                          onPressed: () => Get.back(),
                          tooltip: 'Back',
                        ),
                      ),
                      SizedBox(width: sw(16)),
                      Text(
                        "History",
                        style: TextStyle(
                          fontSize: sw(24),
                          fontWeight: FontWeight.w700,
                          color: kPrimaryText,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                  // Delete Action
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => _showClearDialog(context, controller),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: EdgeInsets.all(sw(8)),
                        child: Icon(
                            Icons.delete_sweep_outlined,
                            color: Colors.red[400],
                            size: sw(26)
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // --- 2. History List ---
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator(color: kAccentColor));
                }

                if (controller.groupedHistory.isEmpty) {
                  return _buildEmptyState(sw, sh);
                }

                return ListView.builder(
                  padding: EdgeInsets.fromLTRB(sw(20), sh(10), sw(20), sh(40)),
                  physics: const BouncingScrollPhysics(),
                  itemCount: controller.groupedHistory.keys.length,
                  itemBuilder: (context, index) {
                    final dateKey = controller.groupedHistory.keys.elementAt(index);
                    final items = controller.groupedHistory[dateKey]!;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Sticky-style Date Header
                        Padding(
                          padding: EdgeInsets.only(top: sh(24), bottom: sh(12), left: sw(4)),
                          child: Row(
                            children: [
                              Container(
                                width: 4,
                                height: 14,
                                decoration: BoxDecoration(
                                    color: kAccentColor.withOpacity(0.5),
                                    borderRadius: BorderRadius.circular(2)
                                ),
                              ),
                              SizedBox(width: sw(8)),
                              Text(
                                dateKey,
                                style: TextStyle(
                                  fontSize: sw(14),
                                  fontWeight: FontWeight.w600,
                                  color: kSecondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Items List
                        ...items.map((item) => _buildModernHistoryCard(item, sw, sh)).toList(),
                      ],
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // --- Modern Card Widget ---
  Widget _buildModernHistoryCard(HistoryItem item, double Function(double) sw, double Function(double) sh) {
    return Container(
      margin: EdgeInsets.only(bottom: sh(16)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1D242B).withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(sw(12)),
        child: Row(
          children: [
            // Product Image
            Hero(
              tag: 'history_${item.productName}_${item.scanDate}',
              child: Container(
                width: sw(72),
                height: sw(72),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FA),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.withOpacity(0.1)),
                ),
                padding: const EdgeInsets.all(8),
                child: (item.imageUrl.isNotEmpty)
                    ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    item.imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (c, e, s) => Icon(Icons.broken_image_outlined, color: Colors.grey[300]),
                  ),
                )
                    : Icon(Icons.fastfood_rounded, color: Colors.grey[300]),
              ),
            ),

            SizedBox(width: sw(16)),

            // Details Column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    item.productName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: sw(16),
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1A1D1E),
                      height: 1.2,
                    ),
                  ),
                  SizedBox(height: sh(4)),
                  Text(
                    item.brand,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: sw(13),
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[500],
                    ),
                  ),
                  SizedBox(height: sh(10)),

                  // Metadata Row (Time + NEW NUTRI SCORE GRAPHIC)
                  Row(
                    children: [
                      // Time Badge
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: sw(8), vertical: sh(4)),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.access_time_rounded, size: sw(12), color: Colors.grey[500]),
                            SizedBox(width: sw(4)),
                            Text(
                              DateFormat('h:mm a').format(item.scanDate),
                              style: TextStyle(
                                fontSize: sw(11),
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const Spacer(),

                      // --- REPLACED: Simple Badge with Graphic ---
                      if (item.nutriScore.isNotEmpty)
                        SizedBox(
                          width: sw(80), // Fixed width to fit nicely in the row
                          child: _buildNutriScoreGraphic(item.nutriScore, sw),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- NEW: Custom Nutri-Score Widget (Ported from Search) ---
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
        color: Colors.white,
        border: Border.all(color: Colors.grey[200]!, width: 1),
        borderRadius: BorderRadius.circular(sw(8)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            child: Text(
              "NUTRI-SCORE",
              style: TextStyle(
                  fontSize: sw(8), // Slightly smaller for list view
                  color: Colors.grey[400],
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5
              ),
            ),
          ),
          SizedBox(height: sw(2)),
          SizedBox(
            height: sw(14), // Slightly smaller height for list view
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Background bars
                Row(
                  children: ['A', 'B', 'C', 'D', 'E'].map((letter) {
                    return Expanded(
                      child: Container(
                        height: sw(8),
                        margin: EdgeInsets.symmetric(horizontal: sw(0.5)),
                        decoration: BoxDecoration(
                            color: colors[letter]!.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(2)
                        ),
                      ),
                    );
                  }).toList(),
                ),
                // Active Letter Pop-out
                Row(
                  children: ['A', 'B', 'C', 'D', 'E'].map((letter) {
                    final isSelected = cleanScore == letter;
                    return Expanded(
                      child: isSelected
                          ? Container(
                        height: sw(14),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colors[letter],
                          borderRadius: BorderRadius.circular(sw(3)),
                          boxShadow: [
                            BoxShadow(
                              color: colors[letter]!.withOpacity(0.4),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            )
                          ],
                        ),
                        child: Text(
                          letter,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: sw(10),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      )
                          : const SizedBox(),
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

  // --- Empty State Widget ---
  Widget _buildEmptyState(double Function(double) sw, double Function(double) sh) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(sw(30)),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(Icons.qr_code_scanner_rounded, size: sw(60), color: Colors.grey[300]),
          ),
          SizedBox(height: sh(24)),
          Text(
            "No Scans Yet",
            style: TextStyle(
              fontSize: sw(20),
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D3142),
            ),
          ),
          SizedBox(height: sh(8)),
          Text(
            "Scan a product to see its history here.",
            style: TextStyle(color: Colors.grey[400], fontSize: sw(14)),
          ),
        ],
      ),
    );
  }

  void _showClearDialog(BuildContext context, HistoryController controller) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Clear History"),
        content: const Text("Are you sure you want to delete all scan history?"),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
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
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text("Clear All"),
          ),
        ],
      ),
    );
  }
}