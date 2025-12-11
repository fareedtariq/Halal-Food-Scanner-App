import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/account_controller.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AccountController());

    // --- Responsive Helpers ---
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    const baseWidth = 440.0;
    const baseHeight = 956.0;

    double sw(double w) => w * screenWidth / baseWidth;
    double sh(double h) => h * screenHeight / baseHeight;
    // --------------------------

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      extendBodyBehindAppBar: true,

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: sh(90),
        automaticallyImplyLeading: false,
        title: Row(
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
              "Account",
              style: TextStyle(
                fontSize: sw(24),
                fontWeight: FontWeight.w700,
                color: Colors.black,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
      ),
    body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF2E8B57)));
        }

        if (controller.user.value == null) {
          return const Center(child: Text("No Profile Information Found"));
        }

        final userData = controller.user.value!;

        return SizedBox(
          height: screenHeight,
          child: Stack(
            children: [
              // 1. Modern Gradient Header
              _buildModernHeader(sw, sh),

              // 2. Main Content
              Positioned.fill(
                top: sh(120),
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: sw(24)),
                  child: Column(
                    children: [
                      SizedBox(height: sh(20)),

                      // 3. Floating Glass Card (Profile Info)
                      _buildGlassProfileCard(userData, sw, sh),

                      SizedBox(height: sh(30)),

                      // 4. Content Sections
                      _buildSectionTitle("Personal Details", sw),
                      _buildModernInfoGroup([
                        _buildInfoRow(Icons.email_rounded, "Email Address", userData.email, sw, sh),
                        _buildDivider(),
                        _buildInfoRow(Icons.phone_rounded, "Phone Number", userData.phone, sw, sh),
                      ], sw),

                      SizedBox(height: sh(24)),

                      _buildSectionTitle("Location", sw),
                      _buildModernInfoGroup([
                        _buildInfoRow(Icons.location_city_rounded, "City", userData.city, sw, sh),
                        _buildDivider(),
                        _buildInfoRow(Icons.public_rounded, "Country", userData.country, sw, sh),
                      ], sw),

                      SizedBox(height: sh(40)),

                      // 5. Premium Logout Button
                      _buildPremiumLogoutButton(controller, sw, sh),

                      SizedBox(height: sh(50)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  // --- COMPONENTS ---

  Widget _buildModernHeader(double Function(double) sw, double Function(double) sh) {
    return Container(
      height: sh(380),
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF2E8B57), // Sea Green
            Color(0xFF145231), // Deep Forest Green
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(45),
          bottomRight: Radius.circular(45),
        ),
      ),
      child: Stack(
        children: [
          // Abstract pattern overlay
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: sw(300),
              height: sw(300),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Colors.white.withOpacity(0.1), Colors.transparent],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 50,
            left: -50,
            child: Container(
              width: sw(200),
              height: sw(200),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Colors.white.withOpacity(0.08), Colors.transparent],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassProfileCard(dynamic userData, double Function(double) sw, double Function(double) sh) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(sw(24)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(sw(30)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2E8B57).withOpacity(0.15),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        children: [
          // Avatar with Glow
          Container(
            padding: EdgeInsets.all(sw(4)),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  spreadRadius: 2,
                )
              ],
            ),
            child: CircleAvatar(
              radius: sw(55),
              backgroundColor: Colors.grey[100],
              backgroundImage: (userData.imageBase64 != null && userData.imageBase64!.isNotEmpty)
                  ? MemoryImage(base64Decode(userData.imageBase64!.split(',').last))
                  : const AssetImage('assets/images/profile_img_sample.jpg') as ImageProvider,
            ),
          ),
          SizedBox(height: sh(16)),

          // Text Info
          Text(
            "${userData.firstName} ${userData.lastName}",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: sw(24),
              fontWeight: FontWeight.w800,
              color: const Color(0xFF1A1A1A),
              letterSpacing: -0.5,
            ),
          ),
          SizedBox(height: sh(8)),

          // Badge
          Container(
            padding: EdgeInsets.symmetric(horizontal: sw(16), vertical: sh(8)),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(sw(20)),
              border: Border.all(color: const Color(0xFF2E8B57).withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified, color: const Color(0xFF2E8B57), size: sw(16)),
                SizedBox(width: sw(6)),
                Text(
                  "Verified Member",
                  style: TextStyle(
                    color: const Color(0xFF2E8B57),
                    fontSize: sw(12),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, double Function(double) sw) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(left: sw(8), bottom: sw(12)),
        child: Text(
          title,
          style: TextStyle(
            fontSize: sw(14),
            fontWeight: FontWeight.w700,
            color: Colors.grey[800],
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildModernInfoGroup(List<Widget> children, double Function(double) sw) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(sw(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, double Function(double) sw, double Function(double) sh) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sw(20), vertical: sh(18)),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(sw(10)),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F7FA),
              borderRadius: BorderRadius.circular(sw(14)),
            ),
            child: Icon(icon, color: const Color(0xFF2E8B57), size: sw(22)),
          ),
          SizedBox(width: sw(16)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: sw(12),
                    color: Colors.grey[500],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: sh(4)),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: sw(16),
                    color: const Color(0xFF1A1A1A),
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Divider(height: 1, thickness: 1, color: Colors.grey[100]),
    );
  }

  Widget _buildPremiumLogoutButton(AccountController controller, double Function(double) sw, double Function(double) sh) {
    return GestureDetector(
      onTap: controller.logout,
      child: Container(
        width: double.infinity,
        height: sh(60),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(sw(20)),
          border: Border.all(color: Colors.red.shade100),
          boxShadow: [
            BoxShadow(
              color: Colors.red.withOpacity(0.05),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout_rounded, color: Colors.red.shade400, size: sw(22)),
            SizedBox(width: sw(12)),
            Text(
              "Sign Out",
              style: TextStyle(
                color: Colors.red.shade400,
                fontSize: sw(16),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}