import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:halal_scanner/features/authentication/controller/profile_controller.dart';

import '../../../utils/constants/colors.dart';
import '../../../utils/constants/image_strings.dart';
import '../../../utils/constants/text_strings.dart';
import '../../../widgets/buttons/responsive_button.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(ProfileController());

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    const baseWidth = 440.0;
    const baseHeight = 956.0;

    double sw(double w) => w * screenWidth / baseWidth;
    double sh(double h) => h * screenHeight / baseHeight;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          "Complete Profile",
          style: TextStyle(
            fontFamily: "Poppins",
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: sw(20),
          ),
        ),
        backgroundColor: const Color(0xFF2E8B57),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: Form(
        key: c.formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: sw(20)),
          child: Column(
            children: [

              SizedBox(height: sh(30)),

              /// Profile Avatar
              Obx(() {
                return GestureDetector(
                  onTap: () => _showImagePicker(context, c),
                  child: CircleAvatar(
                    radius: sw(65),
                    backgroundColor: Colors.grey.shade300,
                    backgroundImage: c.profileImage.value != null
                        ? FileImage(c.profileImage.value!)
                        : const AssetImage(FImages.profile_img_sample)
                    as ImageProvider,
                    child: c.profileImage.value == null
                        ? Icon(Icons.camera_alt,
                        color: Colors.white, size: sw(40))
                        : null,
                  ),
                );
              }),

              SizedBox(height: sh(30)),

              /// First + Last Name
              Row(
                children: [
                  Expanded(
                    child: _field(
                      controller: c.firstNameCtrl,
                      hint: "First Name",
                      icon: Icons.person_outline,
                      validator: (v) => v!.isEmpty ? "Required" : null,
                      screenWidth: screenWidth,
                      baseWidth: baseWidth,
                    ),
                  ),
                  SizedBox(width: sw(15)),
                  Expanded(
                    child: _field(
                      controller: c.lastNameCtrl,
                      hint: "Last Name",
                      icon: Icons.person_outline,
                      screenWidth: screenWidth,
                      baseWidth: baseWidth,
                    ),
                  ),
                ],
              ),

              SizedBox(height: sh(20)),

              /// Email
              _field(
                controller: c.emailCtrl,
                hint: "Email",
                icon: Icons.email,
                validator: c.validateEmail,
                keyboardType: TextInputType.emailAddress,
                screenWidth: screenWidth,
                baseWidth: baseWidth,
              ),

              SizedBox(height: sh(20)),

              /// Contact Number
              _field(
                controller: c.contactCtrl,
                hint: "Contact Number",
                icon: Icons.phone,
                keyboardType: TextInputType.phone,
                screenWidth: screenWidth,
                baseWidth: baseWidth,
              ),

              SizedBox(height: sh(20)),

              /// Country + City
              Row(
                children: [
                  Expanded(
                    child: _field(
                      controller: c.countryCtrl,
                      hint: "Country",
                      icon: Icons.flag_outlined,
                      screenWidth: screenWidth,
                      baseWidth: baseWidth,
                    ),
                  ),
                  SizedBox(width: sw(15)),
                  Expanded(
                    child: _field(
                      controller: c.cityCtrl,
                      hint: "City",
                      icon: Icons.location_city,
                      screenWidth: screenWidth,
                      baseWidth: baseWidth,
                    ),
                  ),
                ],
              ),

              SizedBox(height: sh(40)),

              /// Submit Button
              Obx(() {
                return ResponsiveButton(
                  onPressed: c.isLoading.value ? null : c.saveAndContinue,
                  backgroundColor: FColors.secondaryColor,
                  textColor: Colors.white,
                  sw: sw,
                  sh: sh,
                  baseWidth: baseWidth,
                  screenWidth: screenWidth,
                  width: 343,
                  height: 52,
                  borderRadius: 14,
                  text: FTextStrings.submit,
                  child: c.isLoading.value
                      ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ))
                      : Text(
                    FTextStrings.submit,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: sw(16),
                      color: Colors.white,
                    ),
                  ),
                );
              }),

              SizedBox(height: sh(40)),
            ],
          ),
        ),
      ),
    );
  }

  /// ---- INPUT FIELD WIDGET ----
  Widget _field({
    required TextEditingController controller,
    required String hint,
    required double screenWidth,
    required double baseWidth,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.grey.shade700),
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFE3E3E3),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  /// ---- IMAGE PICKER ----
  void _showImagePicker(BuildContext context, ProfileController c) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo),
            title: const Text("Pick from Gallery"),
            onTap: () async {
              Navigator.pop(context);
              await c.pickImage(ImageSource.gallery);
            },
          ),
          ListTile(
            leading: const Icon(Icons.camera),
            title: const Text("Take Photo"),
            onTap: () async {
              Navigator.pop(context);
              await c.pickImage(ImageSource.camera);
            },
          ),
        ],
      ),
    );
  }
}
