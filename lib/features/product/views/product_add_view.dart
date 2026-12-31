import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:halal_scanner/features/product/controller/product_add_controller.dart';
import '../../../widgets/halal_lens_ui.dart';

class ProductAddView extends StatelessWidget {
  final String barcode;

  const ProductAddView({super.key, required this.barcode});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProductAddController());
    controller.initWithBarcode(barcode);

    return Scaffold(
      backgroundColor: HalalLensColors.background,
      appBar: AppBar(
        elevation: 0,
        title: const Text(
          "Add New Product",
          style: TextStyle(
            color: HalalLensColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: HalalLensColors.surface,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: HalalLensColors.textPrimary,
          ),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- 1. IMAGE UPLOADER ---
              GestureDetector(
                onTap: () => _showImagePickerOptions(context, controller),
                child: Obx(() {
                  bool hasImage = controller.selectedImage.value != null;
                  return Container(
                    height: 200,
                    decoration: BoxDecoration(
                      color: hasImage ? Colors.black : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: hasImage
                          ? null
                          : Border.all(color: Colors.grey.shade300, width: 2),
                      boxShadow: [
                        if (hasImage)
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                      ],
                      image: hasImage
                          ? DecorationImage(
                              image: FileImage(controller.selectedImage.value!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: hasImage
                        ? Stack(
                            children: [
                              Positioned(
                                right: 10,
                                top: 10,
                                child: CircleAvatar(
                                  backgroundColor: Colors.white.withOpacity(
                                    0.8,
                                  ),
                                  child: const Icon(
                                    Icons.edit,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_photo_alternate_outlined,
                                size: 48,
                                color: Colors.blueAccent.shade100,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "Tap to upload product image",
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                  );
                }),
              ),
              const SizedBox(height: 25),

              // --- 2. BARCODE DISPLAY ---
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade100),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.qr_code_2,
                        size: 28,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "BARCODE",
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade800,
                          ),
                        ),
                        Text(
                          barcode,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),

              // --- 3. BASIC INFO CARD ---
              _buildSectionTitle("Basic Details"),
              Card(
                elevation: 2,
                shadowColor: Colors.black12,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _buildTextField(
                        controller.nameController,
                        label: "Product Name",
                        icon: Icons.shopping_bag_outlined,
                        hint: "e.g. Chocolate Cookies",
                      ),
                      const SizedBox(height: 15),
                      _buildTextField(
                        controller.brandsController,
                        label: "Brand / Company",
                        icon: Icons.business,
                        hint: "e.g. Nestle, Oreo",
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              controller.quantityController,
                              label: "Quantity",
                              icon: Icons.scale,
                              hint: "e.g. 200g",
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: _buildTextField(
                              controller.categoriesController,
                              label: "Category",
                              icon: Icons.category_outlined,
                              hint: "e.g. Snacks",
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 25),

              // --- 4. INGREDIENTS CARD ---
              _buildSectionTitle("Ingredients Analysis"),
              Card(
                elevation: 2,
                shadowColor: Colors.black12,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: TextFormField(
                    controller: controller.ingredientsController,
                    maxLines: 5,
                    decoration: InputDecoration(
                      hintText: "Paste the full ingredients list here...",
                      hintStyle: TextStyle(color: Colors.grey.shade400),
                      border: InputBorder.none,
                    ),
                    validator: (v) =>
                        v!.isEmpty ? 'Ingredients are required' : null,
                  ),
                ),
              ),
              const SizedBox(height: 25),

              // --- 5. NUTRITION CARD ---
              _buildSectionTitle("Nutrition Facts (per 100g)"),
              Card(
                elevation: 2,
                shadowColor: Colors.black12,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Theme(
                  data: Theme.of(
                    context,
                  ).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    title: const Text(
                      "Add Nutrition Info (Optional)",
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    leading: const Icon(
                      Icons.analytics_outlined,
                      color: Colors.green,
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildNutriInput(
                              controller.energyController,
                              "Energy (kcal)",
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: _buildNutriInput(
                              controller.fatController,
                              "Fat (g)",
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(
                            child: _buildNutriInput(
                              controller.sugarController,
                              "Sugars (g)",
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: _buildNutriInput(
                              controller.saltController,
                              "Salt (g)",
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // --- SUBMIT BUTTON ---
              Obx(
                () => SizedBox(
                  height: 55,
                  child: ElevatedButton(
                    onPressed: controller.isLoading.value
                        ? null
                        : controller.submitProduct,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      elevation: 5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: controller.isLoading.value
                        ? const SizedBox(
                            height: 25,
                            width: 25,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                          )
                        : const Text(
                            "SAVE PRODUCT",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 1.2,
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGET HELPERS ---

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 5),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: Colors.grey.shade600,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController ctrl, {
    required String label,
    required IconData icon,
    String? hint,
  }) {
    return TextFormField(
      controller: ctrl,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.blueAccent.shade100, size: 22),
        filled: true,
        fillColor: Colors.grey.shade50,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 12,
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(10),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.blueAccent, width: 1.5),
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      validator: (v) =>
          v!.isEmpty && label == "Product Name" ? 'Required' : null,
    );
  }

  Widget _buildNutriInput(TextEditingController ctrl, String label) {
    return TextFormField(
      controller: ctrl,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.grey.shade50,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  void _showImagePickerOptions(
    BuildContext context,
    ProductAddController controller,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Wrap(
            children: [
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.blueAccent,
                  child: Icon(Icons.camera_alt, color: Colors.white),
                ),
                title: const Text('Take a Picture'),
                onTap: () {
                  controller.pickImage(ImageSource.camera);
                  Navigator.of(context).pop();
                },
              ),
              const Divider(),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.purpleAccent,
                  child: Icon(Icons.photo_library, color: Colors.white),
                ),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  controller.pickImage(ImageSource.gallery);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
