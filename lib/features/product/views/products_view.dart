import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../home/views/home_views.dart';
import '../controller/product_controller.dart';

class ProductDetailScreen extends StatefulWidget {
  final String barcode;
  final Map<String, dynamic>? initialProduct;

  const ProductDetailScreen({
    super.key,
    required this.barcode,
    this.initialProduct,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  // We track the selected tab manually because TabBarView
  // conflicts with DraggableScrollableSheet's scroll physics.
  final RxInt _selectedTabIndex = 0.obs;

  @override
  void initState() {
    super.initState();
    Get.put(ProductController()).fetchProduct(
      widget.barcode,
      initialProduct: widget.initialProduct,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ProductController controller = Get.find<ProductController>();

    final Color bgGrey = const Color(0xFFF8F9FA);
    final Color darkText = const Color(0xFF2D3436);

    return Scaffold(
      backgroundColor: Colors.black, // Dark background for the image area
      body: Stack(
        children: [
          // ============================================================
          // 1. BACKGROUND LAYER: Full Screen Product Image
          // ============================================================
          // ============================================================
          // 1. BACKGROUND LAYER: Full Screen Product Image (UPDATED)
          // ============================================================
          Positioned.fill(
            child: Container(
              color: Colors.white, // Adds a nice background for non-square images
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (controller.productImageUrl.isEmpty) {
                  return Center(
                    child: Icon(Icons.image_not_supported, size: 80, color: Colors.grey.shade700),
                  );
                }
                return GestureDetector(
                  onTap: () => Get.to(() => FullScreenImageScreen(imageUrl: controller.productImageUrl)),
                  child: Image.network(
                    controller.productImageUrl,

                    // --- KEY CHANGE HERE ---
                    fit: BoxFit.contain, // Ensures the whole image fits on screen
                    // -----------------------

                    alignment: Alignment.center, // Centers the image
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                              : null,
                          color: const Color(0xFF2ECC71),
                        ),
                      );
                    },
                    errorBuilder: (c, e, s) => Container(
                      color: Colors.grey.shade900,
                      child: const Icon(Icons.broken_image, color: Colors.grey, size: 50),
                    ),
                  ),
                );
              }),
            ),
          ),

          // Gradient Overlay for top buttons visibility
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 120,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.6),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // ============================================================
          // 2. TOP FLOATING BUTTONS (Back & Favorite)
          // ============================================================
          Positioned(
            top: 50,
            left: 20,
            child: _buildCircleButton(
              icon: Icons.arrow_back,
              onTap: () => Get.offAll(() => HomeScreen()),
            ),
          ),
          Positioned(
            top: 50,
            right: 20,
            child: Obx(() => _buildCircleButton(
              icon: controller.isFavorite.value ? Icons.favorite : Icons.favorite_border,
              color: controller.isFavorite.value ? Colors.red : Colors.black87,
              onTap: () => controller.toggleFavorite(),
            )),
          ),

          // ============================================================
          // 3. FOREGROUND LAYER: Draggable Sheet (The "Map Style" Handler)
          // ============================================================
          DraggableScrollableSheet(
            initialChildSize: 0.55, // Covers 55% of screen initially
            minChildSize: 0.20,     // Collapses to 20% (Show full image)
            maxChildSize: 0.95,     // Expands to 95% (Show full details)
            snap: true,             // Snaps to min/max/initial positions
            builder: (BuildContext context, ScrollController scrollController) {
              return Container(
                decoration: BoxDecoration(
                  color: bgGrey,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 15,
                      spreadRadius: 2,
                    )
                  ],
                ),
                child: Obx(() {
                  // Handle Loading State inside the sheet
                  if (controller.isLoading.value) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CircularProgressIndicator(color: Color(0xFF2ECC71)),
                          const SizedBox(height: 20),
                          Text("Fetching data...", style: TextStyle(color: Colors.grey.shade600)),
                        ],
                      ),
                    );
                  }

                  // Handle Not Found State
                  if (controller.productData.isEmpty) {
                    if (controller.lookupErrorMessage.value.isNotEmpty) {
                      return _buildLookupErrorState(controller);
                    }
                    return _buildNotFoundState();
                  }

                  // Main Content ScrollView linked to the DraggableSheet
                  return SingleChildScrollView(
                    controller: scrollController,
                    physics: const ClampingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // --- 3.1 The Handler Pill ---
                        Center(
                          child: Container(
                            width: 60,
                            height: 6,
                            margin: const EdgeInsets.only(top: 12, bottom: 20),
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),

                        // --- 3.2 Product Header Info ---
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _buildHalalBadgeModern(controller),
                                  Text(
                                    controller.quantity != 'N/A' ? controller.quantity : '',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey.shade600,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                controller.productData['product_name'] ?? 'Unknown Product',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'Roboto',
                                  color: darkText,
                                  height: 1.1,
                                ),
                              ),
                              if (controller.statusReason.value.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8.0),
                                  child: Row(
                                    children: [
                                      Icon(Icons.info_outline, size: 16, color: controller.halalStatusColor),
                                      const SizedBox(width: 5),
                                      Expanded(
                                        child: Text(
                                          controller.statusReason.value,
                                          style: TextStyle(
                                            color: controller.halalStatusColor,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              const SizedBox(height: 8),
                              Text(
                                controller.brands,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                              if (controller.isLookupFromCache.value)
                                Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: Text(
                                    controller.isLookupDataStale.value
                                        ? 'Showing cached data; refresh when online.'
                                        : 'Showing recently cached data.',
                                    style: TextStyle(
                                      color: Colors.orange.shade800,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 10),
                              TextButton.icon(
                                onPressed: () => _openOpenFoodFacts(controller),
                                icon: const Icon(Icons.open_in_new, size: 16),
                                label: const Text(
                                  'View source on Open Food Facts',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.green.shade700,
                                  padding: EdgeInsets.zero,
                                ),
                              ),
                              Text(
                                'Data: Open Food Facts, ODbL. Product images: CC-BY-SA.',
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 24),
                              _buildNutriScoreCard(controller),
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),

                        // --- 3.3 Custom Tab Bar ---
                        // Replaces the SliverPersistentHeader to work inside SingleChildScrollView
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              _buildCustomTabItem("Health", 0, controller.halalStatusColor),
                              _buildCustomTabItem("Ingredients", 1, controller.halalStatusColor),
                              _buildCustomTabItem("Feedback", 2, controller.halalStatusColor),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // --- 3.4 Tab Content ---
                        // We render the selected content directly here
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: _getSelectedTabContent(controller),
                        ),

                        // Bottom Padding to ensure content isn't cut off
                        const SizedBox(height: 50),
                      ],
                    ),
                  );
                }),
              );
            },
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // HELPER WIDGETS & BUILDERS
  // =========================================================================

  Future<void> _openOpenFoodFacts(ProductController controller) async {
    final barcode = controller.productData['code']?.toString() ??
        controller.productData['barcode']?.toString() ??
        '';
    if (barcode.isEmpty) return;
    final uri = Uri.https('world.openfoodfacts.org', '/product/$barcode');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  /// A helper widget to build the floating circular buttons at the top
  Widget _buildCircleButton({
    required IconData icon,
    required VoidCallback onTap,
    Color color = Colors.black87
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 45,
        width: 45,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 8,
              offset: Offset(0, 2),
            )
          ],
        ),
        child: Icon(icon, color: color, size: 22),
      ),
    );
  }

  /// Builds a single item for the custom tab bar
  Widget _buildCustomTabItem(String text, int index, Color activeColor) {
    return Expanded(
      child: GestureDetector(
        onTap: () => _selectedTabIndex.value = index,
        child: Obx(() {
          bool isActive = _selectedTabIndex.value == index;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: isActive ? activeColor : Colors.transparent,
              borderRadius: BorderRadius.circular(25),
            ),
            alignment: Alignment.center,
            child: Text(
              text,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: isActive ? Colors.white : Colors.grey.shade600,
              ),
            ),
          );
        }),
      ),
    );
  }

  /// Switches between the tab content widgets
  Widget _getSelectedTabContent(ProductController controller) {
    switch (_selectedTabIndex.value) {
      case 0:
        return _buildHealthTab(controller);
      case 1:
        return _buildIngredientsTab(controller);
      case 2:
        return _buildFeedbackTab(controller);
      default:
        return _buildHealthTab(controller);
    }
  }

  // ===================== ORIGINAL CONTENT TABS =====================

  Widget _buildHealthTab(ProductController controller) {
    // IMPORTANT: removed SingleChildScrollView here because the parent is already scrollable
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          _buildNutritionCard(
              "Energy",
              controller.calories,
              Icons.local_fire_department_rounded,
              Colors.orange,
              "kcal"
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                  child: _buildNutritionCardSmall(
                      "Protein",
                      controller.proteins,
                      Icons.fitness_center,
                      Colors.blue
                  )
              ),
              const SizedBox(width: 16),
              Expanded(
                  child: _buildNutritionCardSmall(
                      "Carbs",
                      controller.carbohydrates,
                      Icons.bakery_dining,
                      Colors.amber
                  )
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                  child: _buildNutritionCardSmall(
                      "Fats",
                      controller.fats,
                      Icons.water_drop,
                      Colors.redAccent
                  )
              ),
              const SizedBox(width: 16),
              Expanded(
                  child: _buildNutritionCardSmall(
                      "Sugar",
                      controller.sugars,
                      Icons.icecream,
                      Colors.pink
                  )
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildNutritionCard(
              "Salt",
              controller.salt,
              Icons.grain,
              Colors.grey,
              "g"
          ),
        ],
      ),
    );
  }

  Widget _buildIngredientsTab(ProductController controller) {
    // 1. Allergens Formatting
    String formattedAllergens = 'None';
    if (controller.allergens.isNotEmpty && controller.allergens != 'None') {
      formattedAllergens = controller.allergens.split(',').map((e) {
        return e.replaceAll('en:', '').trim().capitalizeFirst;
      }).join(', ');
    }

    // 2. Ingredients List (Simple Text/Chips)
    final String rawIngredients = controller.ingredients;
    List<Map<String, dynamic>> ingredientsChips = [];
    if (rawIngredients.isNotEmpty && rawIngredients != 'Not specified') {
      ingredientsChips = controller.parseIngredientsWithPercentages(rawIngredients);
    }

    // 3. Ingredient Information (Detailed List with Percentages from API)
    List<dynamic> detailedList = controller.ingredientsListDetailed;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- SECTION 1: ALLERGENS ---
          if (formattedAllergens != 'None') ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF5F5),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFFFE3E3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 22),
                      SizedBox(width: 8),
                      Text(
                          "Allergens",
                          style: TextStyle(
                              color: Colors.redAccent,
                              fontWeight: FontWeight.bold,
                              fontSize: 16
                          )
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                      formattedAllergens,
                      style: const TextStyle(
                          color: Color(0xFF2D3436),
                          fontSize: 16,
                          height: 1.5,
                          fontWeight: FontWeight.w500
                      )
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],

          // --- SECTION 2: INGREDIENTS (Chips) ---
          const Text(
              "Ingredients",
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3436)
              )
          ),
          const SizedBox(height: 16),
          if (ingredientsChips.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 10,
              children: ingredientsChips.map((ing) {
                String name = ing['name'] ?? '';
                // Clean up name
                name = name.replaceAll(RegExp(r'[\[\](){}]'), '');

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Text(
                    name.capitalizeFirst ?? name,
                    style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade800,
                        fontWeight: FontWeight.w500
                    ),
                  ),
                );
              }).toList(),
            )
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12)
              ),
              child: const Text(
                  "No textual ingredients data available.",
                  style: TextStyle(color: Colors.grey)
              ),
            ),

          const SizedBox(height: 30),

          // --- SECTION 3: INGREDIENT INFORMATION (Detailed List) ---
          if (detailedList.isNotEmpty) ...[
            const Text(
                "Ingredient information",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3436)
                )
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4)
                  ),
                ],
              ),
              child: ListView.separated(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: detailedList.length,
                separatorBuilder: (c, i) => Divider(height: 1, color: Colors.grey.shade100),
                itemBuilder: (context, index) {
                  final item = detailedList[index];
                  String name = item['text']?.toString() ?? item['id']?.toString().replaceAll('en:', '') ?? 'Unknown';
                  name = name.capitalizeFirst ?? name;

                  // Try to get percentage
                  String percentDisplay = "";
                  if (item['percent_estimate'] != null) {
                    double val = double.parse(item['percent_estimate'].toString());
                    percentDisplay = "${val.toStringAsFixed(1)}% (estimate)";
                  } else if (item['percent_max'] != null) {
                    percentDisplay = "< ${item['percent_max']}%";
                  }

                  // Skip if name is empty
                  if (name.isEmpty) return const SizedBox.shrink();

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF2D3436)
                            ),
                          ),
                        ),
                        if (percentDisplay.isNotEmpty)
                          Text(
                            percentDisplay,
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade600
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFeedbackTab(ProductController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 20,
                      offset: const Offset(0, 5)
                  )
                ]
            ),
            child: Column(
              children: [
                Icon(Icons.flag_rounded, size: 48, color: Colors.green.shade400),
                const SizedBox(height: 16),
                const Text(
                    "Report Inaccuracy",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
                ),
                const SizedBox(height: 8),
                Text(
                    "Is the Halal/Haram status incorrect? Let us know.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade500)
                ),
                const SizedBox(height: 24),
                TextField(
                  maxLines: 4,
                  decoration: InputDecoration(
                      hintText: "Type your feedback here...",
                      hintStyle: TextStyle(color: Colors.grey.shade400),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none
                      ),
                      contentPadding: const EdgeInsets.all(16)
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () {
                      Get.snackbar(
                          "Sent",
                          "Thanks for your help!",
                          backgroundColor: Colors.green,
                          colorText: Colors.white,
                          margin: const EdgeInsets.all(16)
                      );
                    },
                    style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2ECC71),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))
                    ),
                    child: const Text(
                        "Submit Feedback",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold
                        )
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===================== OTHER WIDGETS =====================

  Widget _buildNutriScoreCard(ProductController controller) {
    String score = controller.nutriScore;
    if (score == 'N/A' || score.isEmpty) return const SizedBox.shrink();

    Color getScoreColor(String grade) {
      switch (grade) {
        case 'A': return const Color(0xFF008040);
        case 'B': return const Color(0xFF85BB2F);
        case 'C': return const Color(0xFFFECB02);
        case 'D': return const Color(0xFFEE8100);
        case 'E': return const Color(0xFFE63E11);
        default: return Colors.grey;
      }
    }
    Color activeColor = getScoreColor(score);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4)
          ),
        ],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                  "NUTRI-SCORE",
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF2D3436),
                      letterSpacing: 0.5
                  )
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  _buildOfficialBox('A', getScoreColor('A'), score),
                  _buildOfficialBox('B', getScoreColor('B'), score),
                  _buildOfficialBox('C', getScoreColor('C'), score),
                  _buildOfficialBox('D', getScoreColor('D'), score),
                  _buildOfficialBox('E', getScoreColor('E'), score),
                ],
              ),
            ],
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                          text: "Score: ",
                          style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 16,
                              fontWeight: FontWeight.w600
                          )
                      ),
                      TextSpan(
                          text: score,
                          style: TextStyle(
                              color: activeColor,
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              fontFamily: 'Roboto'
                          )
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                    controller.nutriScoreDescription,
                    style: TextStyle(
                        color: activeColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w600
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfficialBox(String letter, Color color, String currentScore) {
    bool isActive = letter == currentScore;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: isActive ? 34 : 22,
      height: isActive ? 40 : 32,
      margin: const EdgeInsets.symmetric(horizontal: 1),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(isActive ? 8 : 4),
        boxShadow: isActive
            ? [BoxShadow(color: color.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 4))]
            : null,
      ),
      child: Center(
        child: Text(
          letter,
          style: TextStyle(
              color: Colors.white.withOpacity(isActive ? 1.0 : 0.7),
              fontWeight: FontWeight.bold,
              fontSize: isActive ? 20 : 12
          ),
        ),
      ),
    );
  }

  Widget _buildNotFoundState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 20),
          Text(
              "Product Not Found",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey.shade600)
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: () async {
              final uri = Uri.https(
                'world.openfoodfacts.org',
                '/cgi/product.pl',
                {'type': 'edit', 'code': widget.barcode},
              );
              await launchUrl(
                uri,
                mode: LaunchMode.externalApplication,
              );
            },
            icon: const Icon(Icons.add_circle_outline),
            label: const Text('Add this product on Open Food Facts'),
          ),
        ],
      ),
    );
  }

  Widget _buildLookupErrorState(ProductController controller) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off_rounded, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            const Text(
              'Unable to load product',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              controller.lookupErrorMessage.value,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => controller.fetchProduct(widget.barcode),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHalalBadgeModern(ProductController controller) {
    Color color = controller.halalStatusColor;
    String text = controller.halalStatus.toUpperCase();
    IconData icon;
    if (text == 'HALAL') {
      icon = Icons.check_circle_rounded;
    } else if (text == 'HARAM') {
      icon = Icons.cancel_rounded;
    } else {
      icon = Icons.help_outline_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.2))
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Text(
              text,
              style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  letterSpacing: 1
              )
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionCard(String title, String value, IconData icon, Color color, String unit) {
    final displayValue = value == 'N/A' ? 'N/A' : '$value $unit';
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 15,
                offset: const Offset(0, 5)
            )
          ]
      ),
      child: Row(
        children: [
          Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 24)
          ),
          const SizedBox(width: 20),
          Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    title,
                    style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 13,
                        fontWeight: FontWeight.w600
                    )
                ),
                Text(
                    displayValue,
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3436)
                    )
                )
              ]
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionCardSmall(String title, String value, IconData icon, Color color) {
    final displayValue = value == 'N/A' ? 'N/A' : '$value g';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 15,
                offset: const Offset(0, 5)
            )
          ]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 20)
          ),
          const SizedBox(height: 16),
          Text(
              title,
              style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 13,
                  fontWeight: FontWeight.w600
              )
          ),
          const SizedBox(height: 4),
          Text(
              displayValue,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3436)
              )
          ),
        ],
      ),
    );
  }
}

class FullScreenImageScreen extends StatelessWidget {
  final String imageUrl;
  const FullScreenImageScreen({super.key, required this.imageUrl});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
          backgroundColor: Colors.black,
          iconTheme: const IconThemeData(color: Colors.white)
      ),
      body: Center(child: InteractiveViewer(child: Image.network(imageUrl))),
    );
  }
}