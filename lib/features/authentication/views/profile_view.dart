import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../controller/profile_controller.dart';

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
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Complete Profile"),
        centerTitle: true,
        backgroundColor: const Color(0xFF2E8B57),
        elevation: 0,
      ),
      body: Form(
        key: c.formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: sw(20), vertical: sh(20)),
          child: Column(
            children: [
              /// Avatar + Camera
              Obx(() => Stack(
                children: [
                  CircleAvatar(
                    radius: sw(65),
                    backgroundColor: Colors.grey.shade300,
                    backgroundImage: c.profileImage.value != null
                        ? FileImage(c.profileImage.value!)
                        : const AssetImage('assets/images/profile_img_sample.jpg') as ImageProvider,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: () => _showImagePicker(context, c),
                      child: CircleAvatar(
                        radius: sw(20),
                        backgroundColor: const Color(0xFF2E8B57),
                        child: Icon(Icons.camera_alt, color: Colors.white, size: sw(20)),
                      ),
                    ),
                  )
                ],
              )),
              SizedBox(height: sh(30)),

              /// First & Last Name
              Row(
                children: [
                  Expanded(
                      child: _field(
                          controller: c.firstNameCtrl,
                          hint: "First Name",
                          icon: Icons.person_outline,
                          validator: (v) => v!.isEmpty ? "Required" : null)),
                  SizedBox(width: sw(15)),
                  Expanded(
                      child: _field(
                          controller: c.lastNameCtrl,
                          hint: "Last Name",
                          icon: Icons.person_outline,
                          validator: (v) => v!.isEmpty ? "Required" : null)),
                ],
              ),
              SizedBox(height: sh(20)),

              /// Email
              _field(
                controller: c.emailCtrl,
                hint: "Email",
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: c.validateEmail,
              ),
              SizedBox(height: sh(20)),

              /// Phone (readonly)
              _field(
                controller: c.contactCtrl,
                hint: "Contact Number",
                icon: Icons.phone_outlined,
                readOnly: true,
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),
              SizedBox(height: sh(20)),

              /// Country
              _field(
                controller: c.countryCtrl,
                hint: "Country",
                icon: Icons.flag_outlined,
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),
              SizedBox(height: sh(20)),

              /// City Dropdown — PROFESSIONAL UI
              Obx(() => DropdownButtonFormField<String>(
                value: c.selectedCity.value,
                items: c.cities
                    .map((city) => DropdownMenuItem(
                  value: city,
                  child: Text(city),
                ))
                    .toList(),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.location_city, color: Colors.grey),
                  filled: true,
                  fillColor: Colors.white,
                  hintText: "Select City",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (v) => v == null ? "Required" : null,
                onChanged: (v) => c.selectedCity.value = v,
              )),
              SizedBox(height: sh(40)),

              /// Submit Button — TEXT FIXED TO WHITE
              Obx(() => SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: c.isLoading.value ? null : c.saveAndContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E8B57),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: c.isLoading.value
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                    "Submit",
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.white, // <-- FIXED WHITE TEXT
                    ),
                  ),
                ),
              )),

              SizedBox(height: sh(30)),
            ],
          ),
        ),
      ),
    );
  }

  /// Custom Field Widget
  Widget _field({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    double Function(double)? sw,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    bool readOnly = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      readOnly: readOnly,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.grey),
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  /// BottomSheet — Image Picker
  void _showImagePicker(BuildContext context, ProfileController c) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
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
