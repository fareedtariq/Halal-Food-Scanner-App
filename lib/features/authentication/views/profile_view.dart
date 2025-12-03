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
              /// Profile Avatar with Edit Icon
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
                        backgroundColor: Colors.green,
                        child: Icon(Icons.camera_alt, color: Colors.white, size: sw(20)),
                      ),
                    ),
                  )
                ],
              )),
              SizedBox(height: sh(30)),

              /// Name Fields
              Row(
                children: [
                  Expanded(child: _field(c.firstNameCtrl, "First Name", sw, validator: (v) => v!.isEmpty ? "Required" : null)),
                  SizedBox(width: sw(15)),
                  Expanded(child: _field(c.lastNameCtrl, "Last Name", sw, validator: (v) => v!.isEmpty ? "Required" : null)),
                ],
              ),
              SizedBox(height: sh(20)),

              /// Email
              _field(c.emailCtrl, "Email", sw, keyboardType: TextInputType.emailAddress, validator: c.validateEmail),
              SizedBox(height: sh(20)),

              /// Phone (read-only)
              _field(c.contactCtrl, "Contact Number", sw, readOnly: true, validator: (v) => v!.isEmpty ? "Required" : null),
              SizedBox(height: sh(20)),

              /// Country
              _field(c.countryCtrl, "Country", sw, validator: (v) => v!.isEmpty ? "Required" : null),
              SizedBox(height: sh(20)),

              /// City Dropdown
              Obx(() => DropdownButtonFormField<String>(
                value: c.selectedCity.value,
                items: c.cities.map((city) => DropdownMenuItem(
                  value: city,
                  child: Text(city),
                )).toList(),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.location_city, color: Colors.grey),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                ),
                hint: const Text("Select City"),
                validator: (v) => v == null ? "Required" : null,
                onChanged: (v) => c.selectedCity.value = v,
              )),
              SizedBox(height: sh(40)),

              /// Submit Button
              Obx(() => SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: c.isLoading.value ? null : c.saveAndContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E8B57),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: c.isLoading.value
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Submit", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              )),
              SizedBox(height: sh(30)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String hint, double Function(double) sw,
      {TextInputType keyboardType = TextInputType.text,
        String? Function(String?)? validator,
        bool readOnly = false}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      validator: validator,
      readOnly: readOnly,
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.person_outline, color: Colors.grey),
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      ),
    );
  }

  void _showImagePicker(BuildContext context, ProfileController c) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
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
