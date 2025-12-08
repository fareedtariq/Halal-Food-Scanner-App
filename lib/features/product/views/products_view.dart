import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../home/views/home_views.dart';
import '../controller/product_controller.dart';

class ProductDetailScreen extends StatefulWidget {
  final String barcode;

  const ProductDetailScreen({super.key, required this.barcode});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  // Variable to track scroll position for title visibility
  final ScrollController _scrollController = ScrollController();
  final RxBool _showTitle = false.obs;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      // Show title when scrolled past 250 pixels
      if (_scrollController.offset > 250 && !_showTitle.value) {
        _showTitle.value = true;
      } else if (_scrollController.offset <= 250 && _showTitle.value) {
        _showTitle.value = false;
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Inject Controller
    final ProductController controller = Get.put(ProductController());
    controller.fetchProduct(widget.barcode);

    // Default UI Colors
    final Color darkText = const Color(0xFF2D3436);
    final Color bgGrey = const Color(0xFFF8F9FA);

    return Scaffold(
      backgroundColor: bgGrey,
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Use HalalStatusColor if available, else standard Green
                CircularProgressIndicator(color: const Color(0xFF2ECC71)),
                const SizedBox(height: 20),
                Text("Fetching data...", style: TextStyle(color: Colors.grey.shade600)),
              ],
            ),
          );
        }

        if (controller.productData.isEmpty) {
          return _buildNotFoundState();
        }

        // DYNAMIC COLOR based on status (Green/Red/Orange)
        final statusColor = controller.halalStatusColor;

        return DefaultTabController(
          length: 3,
          child: NestedScrollView(
            controller: _scrollController,
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                // 1. App Bar with Scroll Logic
                SliverAppBar(
                  expandedHeight: 340,
                  pinned: true,
                  stretch: true,
                  backgroundColor: statusColor, // Updated to use dynamic status color
                  elevation: 0,
                  centerTitle: true,

                  // Title fades in only when scrolled up
                  title: Obx(() => AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: _showTitle.value ? 1.0 : 0.0,
                    child: Text(
                      controller.halalStatus.toUpperCase(), // Shows HALAL/HARAM in title
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  )),

                  leading: Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _showTitle.value ? Colors.transparent : Colors.white.withOpacity(0.9),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: Icon(Icons.arrow_back, color: _showTitle.value ? Colors.white : Colors.black87),
                      onPressed: () => Get.offAll(() => HomeScreen()),
                    ),
                  ),
                  actions: [
                    Container(
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _showTitle.value ? Colors.transparent : Colors.white.withOpacity(0.9),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: Icon(
                          controller.isFavorite.value ? Icons.favorite : Icons.favorite_border,
                          color: controller.isFavorite.value ? Colors.red : (_showTitle.value ? Colors.white : Colors.black87),
                        ),
                        onPressed: () => controller.toggleFavorite(),
                      ),
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    stretchModes: const [StretchMode.zoomBackground],
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        _buildProductImage(controller),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.black26, Colors.transparent],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  bottom: PreferredSize(
                    preferredSize: const Size.fromHeight(30),
                    child: Container(
                      height: 30,
                      decoration: BoxDecoration(
                        color: bgGrey,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                      ),
                    ),
                  ),
                ),

                // 2. Body Content
                SliverToBoxAdapter(
                  child: Container(
                    color: bgGrey,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 60,
                            height: 6,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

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

                        // NEW: DISPLAY THE REASON (Why is it Haram/Masbooh?)
                        if(controller.statusReason.value.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Row(
                              children: [
                                Icon(Icons.info_outline, size: 16, color: statusColor),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    controller.statusReason.value,
                                    style: TextStyle(color: statusColor, fontWeight: FontWeight.w600, fontSize: 14),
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

                        const SizedBox(height: 24),

                        // Nutri-Score
                        _buildNutriScoreCard(controller),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),

                // 3. Sticky Tab Bar
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _StickyTabBarDelegate(
                    TabBar(
                      labelColor: Colors.white,
                      unselectedLabelColor: Colors.grey.shade600,
                      labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      indicatorSize: TabBarIndicatorSize.tab,
                      indicator: BoxDecoration(
                        color: statusColor, // Tabs match the status color
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(color: statusColor.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 4))
                        ],
                      ),
                      dividerColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      labelPadding: const EdgeInsets.symmetric(horizontal: 0),
                      tabs: const [
                        Tab(text: "Health"),
                        Tab(text: "Ingredients"),
                        Tab(text: "Feedback"),
                      ],
                    ),
                    color: bgGrey,
                  ),
                ),
              ];
            },
            body: Container(
              color: bgGrey,
              child: TabBarView(
                children: [
                  _buildHealthTab(controller),
                  _buildIngredientsTab(controller),
                  _buildFeedbackTab(controller),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  // ===================== WIDGETS =====================

  Widget _buildNutriScoreCard(ProductController controller) {
    String score = controller.nutriScore.toUpperCase();
    if (score == 'N/A' || score.isEmpty) return const SizedBox.shrink();

    Color getScoreColor(String grade) {
      switch (grade) {
        case 'A': return const Color(0xFF008040); // Dark Green
        case 'B': return const Color(0xFF85BB2F); // Light Green
        case 'C': return const Color(0xFFFECB02); // Yellow
        case 'D': return const Color(0xFFEE8100); // Orange
        case 'E': return const Color(0xFFE63E11); // Red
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
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // LEFT: The Official Graphic (Scale)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "NUTRI-SCORE",
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF2D3436),
                  letterSpacing: 0.5,
                ),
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

          // RIGHT: Explanation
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
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(
                        text: score,
                        style: TextStyle(
                          color: activeColor,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Roboto',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  controller.nutriScoreDescription,
                  style: TextStyle(
                    color: Colors.grey.shade800,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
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
            fontSize: isActive ? 20 : 12,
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
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  // UPDATED: Now supports MASBOOH state via Controller logic
  Widget _buildHalalBadgeModern(ProductController controller) {
    Color color = controller.halalStatusColor;
    String text = controller.halalStatus.toUpperCase();

    IconData icon;
    if (text == 'HALAL') {
      icon = Icons.check_circle_rounded;
    } else if (text == 'HARAM') {
      icon = Icons.cancel_rounded;
    } else {
      icon = Icons.help_outline_rounded; // Masbooh icon
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1),
          ),
        ],
      ),
    );
  }

  Widget _buildHealthTab(ProductController controller) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          _buildNutritionCard("Energy", controller.calories, Icons.local_fire_department_rounded, Colors.orange, "kcal"),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildNutritionCardSmall("Protein", controller.proteins, Icons.fitness_center, Colors.blue)),
              const SizedBox(width: 16),
              Expanded(child: _buildNutritionCardSmall("Carbs", controller.carbohydrates, Icons.bakery_dining, Colors.amber)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildNutritionCardSmall("Fats", controller.fats, Icons.water_drop, Colors.redAccent)),
              const SizedBox(width: 16),
              Expanded(child: _buildNutritionCardSmall("Sugar", controller.sugars, Icons.icecream, Colors.pink)),
            ],
          ),
          const SizedBox(height: 16),
          _buildNutritionCard("Salt", controller.salt, Icons.grain, Colors.grey, "g"),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildNutritionCard(String title, String value, IconData icon, Color color, String unit) {
    final displayValue = value == '0' || value == 'N/A' ? 'N/A' : '$value$unit';
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(color: Colors.grey.shade500, fontSize: 13, fontWeight: FontWeight.w600)),
              Text(displayValue, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2D3436))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionCardSmall(String title, String value, IconData icon, Color color) {
    final displayValue = value == '0' || value == 'N/A' ? 'N/A' : '$value g';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 16),
          Text(title, style: TextStyle(color: Colors.grey.shade500, fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(displayValue, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2D3436))),
        ],
      ),
    );
  }

  Widget _buildIngredientsTab(ProductController controller) {
    final String rawIngredients = controller.ingredients;
    List<String> ingredientsList = [];
    if (rawIngredients.isNotEmpty && rawIngredients != 'Not specified') {
      ingredientsList = rawIngredients.split(',').map((e) => e.trim().replaceAll(RegExp(r'[\._]'), '')).toList();
    }

    String formattedAllergens = 'None';
    if (controller.allergens.isNotEmpty && controller.allergens != 'None') {
      formattedAllergens = controller.allergens.split(',').map((e) {
        return e.replaceAll('en:', '').trim().capitalizeFirst;
      }).join(', ');
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                      Text("Allergens Detected", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(formattedAllergens, style: const TextStyle(color: Color(0xFF2D3436), fontSize: 15, height: 1.5)),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
          const Text("Ingredients List", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2D3436))),
          const SizedBox(height: 16),
          if (ingredientsList.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 10,
              children: ingredientsList.map((ing) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Text(
                    ing.capitalizeFirst ?? ing,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade800, fontWeight: FontWeight.w500),
                  ),
                );
              }).toList(),
            )
          else
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: const Text("No ingredients data available.", style: TextStyle(color: Colors.grey)),
            ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildFeedbackTab(ProductController controller) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 5))],
            ),
            child: Column(
              children: [
                Icon(Icons.flag_rounded, size: 48, color: Colors.green.shade400),
                const SizedBox(height: 16),
                const Text("Report Inaccuracy", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text("Is the Halal/Haram status incorrect? Let us know.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade500)),
                const SizedBox(height: 24),
                TextField(
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: "Type your feedback here...",
                    hintStyle: TextStyle(color: Colors.grey.shade400),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.all(16),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () {
                      Get.snackbar("Sent", "Thanks for your help!", backgroundColor: Colors.green, colorText: Colors.white, margin: const EdgeInsets.all(16));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2ECC71),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text("Submit Feedback", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductImage(ProductController controller) {
    String imageUrl = controller.productImageUrl;
    if (imageUrl.isNotEmpty) {
      return GestureDetector(
        onTap: () => Get.to(() => FullScreenImageScreen(imageUrl: imageUrl)),
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                    : null,
                color: Colors.white,
              ),
            );
          },
          errorBuilder: (c, e, s) => Container(color: Colors.grey.shade100, child: const Icon(Icons.broken_image, color: Colors.grey, size: 50)),
        ),
      );
    }
    return Container(
      color: Colors.grey.shade100,
      child: Icon(Icons.image_not_supported, size: 50, color: Colors.grey.shade400),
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
      appBar: AppBar(backgroundColor: Colors.black, iconTheme: const IconThemeData(color: Colors.white)),
      body: Center(child: InteractiveViewer(child: Image.network(imageUrl))),
    );
  }
}

class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  final Color color;
  const _StickyTabBarDelegate(this.tabBar, {this.color = Colors.white});
  @override
  double get minExtent => tabBar.preferredSize.height + 16;
  @override
  double get maxExtent => tabBar.preferredSize.height + 16;
  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: color,
      alignment: Alignment.center,
      child: tabBar,
    );
  }
  @override
  bool shouldRebuild(_StickyTabBarDelegate oldDelegate) => tabBar != oldDelegate.tabBar;
}