import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/account_controller.dart';
import '../../../widgets/halal_lens_ui.dart';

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
      backgroundColor: HalalLensColors.background,

      appBar: AppBar(
        backgroundColor: HalalLensColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: sh(72),
        leading: IconButton(
          onPressed: Get.back,
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Row(
          children: [
            const Text(
              'Your profile',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: HalalLensColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const LoadingWidget(label: 'Loading your account…');
        }

        if (controller.user.value == null) {
          return const EmptyStateWidget(
            icon: Icons.person_off_outlined,
            title: 'Profile unavailable',
            description: 'No account information is available right now.',
          );
        }

        final userData = controller.user.value!;

        return SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(sw(18), sh(8), sw(18), sh(28)),
            child: Column(
              children: [
                _buildGlassProfileCard(userData, sw, sh),
                SizedBox(height: sh(24)),
                _buildSectionTitle('Account information', sw),
                _buildModernInfoGroup([
                  _buildInfoRow(
                    Icons.email_outlined,
                    'Email address',
                    userData.email,
                    sw,
                    sh,
                  ),
                  _buildDivider(),
                  _buildInfoRow(
                    Icons.phone_outlined,
                    'Phone number',
                    userData.phone,
                    sw,
                    sh,
                  ),
                  _buildDivider(),
                  _buildInfoRow(
                    Icons.location_on_outlined,
                    'Location',
                    [userData.city, userData.country]
                        .where((value) => value.toString().trim().isNotEmpty)
                        .join(', '),
                    sw,
                    sh,
                  ),
                ], sw),
                SizedBox(height: sh(24)),
                _buildSectionTitle('About HalalScans', sw),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(sw(18)),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(sw(20)),
                    border: Border.all(color: HalalLensColors.border),
                  ),
                  child: const Text(
                    'Product information comes from Open Food Facts. Ingredient signals are informational and do not replace independent certification.',
                    style: TextStyle(
                      color: HalalLensColors.textSecondary,
                      fontSize: 13,
                      height: 1.45,
                    ),
                  ),
                ),
                SizedBox(height: sh(28)),
                _buildPremiumLogoutButton(controller, sw, sh),
              ],
            ),
          ),
        );
      }),
    );
  }

  // --- COMPONENTS ---
  Widget _buildGlassProfileCard(
    dynamic userData,
    double Function(double) sw,
    double Function(double) sh,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(sw(20)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(sw(22)),
        border: Border.all(color: HalalLensColors.border),
        boxShadow: [
          BoxShadow(
            color: HalalLensColors.darkGreen.withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            child: CircleAvatar(
              radius: sw(44),
              backgroundColor: const Color(0xFFE7F2EB),
              foregroundImage: _profileImage(userData),
              child: Text(
                _initials(userData.firstName, userData.lastName),
                style: TextStyle(
                  color: HalalLensColors.darkGreen,
                  fontSize: sw(24),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          SizedBox(height: sh(16)),

          Text(
            "${userData.firstName} ${userData.lastName}",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: sw(22),
              fontWeight: FontWeight.w800,
              color: HalalLensColors.textPrimary,
            ),
          ),
          SizedBox(height: sh(10)),
          Container(
            padding: EdgeInsets.symmetric(horizontal: sw(12), vertical: sh(6)),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4ED),
              borderRadius: BorderRadius.circular(sw(20)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.person_outline_rounded,
                  color: HalalLensColors.primary,
                  size: sw(15),
                ),
                SizedBox(width: sw(6)),
                const Text(
                  'Account profile',
                  style: TextStyle(
                    color: HalalLensColors.primary,
                    fontSize: 12,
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

  ImageProvider _profileImage(dynamic userData) {
    final imageBase64 = userData.imageBase64?.toString() ?? '';
    if (imageBase64.isNotEmpty) {
      try {
        return MemoryImage(base64Decode(imageBase64.split(',').last));
      } on FormatException {
        return const AssetImage('assets/images/profile_img_sample.jpg');
      }
    }
    return const AssetImage('assets/images/profile_img_sample.jpg');
  }

  String _initials(String firstName, String lastName) {
    final first = firstName.trim();
    final last = lastName.trim();
    return '${first.isEmpty ? '' : first[0]}${last.isEmpty ? '' : last[0]}'
        .toUpperCase();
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

  Widget _buildModernInfoGroup(
    List<Widget> children,
    double Function(double) sw,
  ) {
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

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value,
    double Function(double) sw,
    double Function(double) sh,
  ) {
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

  Widget _buildPremiumLogoutButton(
    AccountController controller,
    double Function(double) sw,
    double Function(double) sh,
  ) {
    return GestureDetector(
      onTap: controller.isLoggingOut.value ? null : controller.logout,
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
            Icon(
              Icons.logout_rounded,
              color: Colors.red.shade400,
              size: sw(22),
            ),
            SizedBox(width: sw(12)),
            Text(
              controller.isLoggingOut.value ? "Signing out..." : "Sign Out",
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
