import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:halal_scanner/features/home/views/account_view.dart';
import 'package:halal_scanner/features/home/views/history_view.dart';
import 'package:halal_scanner/features/home/views/search_view.dart';

import '../../authentication/controller/auth_flow_controller.dart';
import '../../authentication/controller/auth_flow_policy.dart';
import '../controller/search_controller.dart' as home_search;
import '../../../widgets/halal_lens_ui.dart';
import '../controller/home_controller.dart';

const _logoMarkSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">
  <path d="M8 12V8h4M20 8h4v4M24 20v4h-4M12 24H8v-4"
    fill="none" stroke="#08302A" stroke-width="2.2"
    stroke-linecap="round" stroke-linejoin="round"/>
  <path d="m11.5 16.5 3 3 6-7" fill="none" stroke="#08302A"
    stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

const _scanIconSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
  <path d="M4 8V4h4M16 4h4v4M20 16v4h-4M8 20H4v-4M8 8v8M12 8v8M16 8v8"
    fill="none" stroke="#08302A" stroke-width="2.1"
    stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

const _homeIconSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
  <path d="M4 11 12 4l8 7v9h-5v-6H9v6H4z"
    fill="none" stroke="#08302A" stroke-width="1.8"
    stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

const _historyIconSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
  <path d="M4 12a8 8 0 1 0 16 0a8 8 0 1 0-16 0M12 8v4l3 2"
    fill="none" stroke="#51605B" stroke-width="1.8"
    stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final HomeController controller = Get.put(HomeController(), permanent: true);

  @override
  Widget build(BuildContext context) {
    final safeTop = MediaQuery.paddingOf(context).top;
    final headerTopPadding = (44 - safeTop).clamp(0.0, 20.0).toDouble();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: HalalLensColors.primary,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) SystemNavigator.pop();
        },
        child: Scaffold(
          backgroundColor: HalalLensColors.primary,
          body: SafeArea(
            bottom: false,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: _buildHeader(topPadding: headerTopPadding),
                ),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildRecentScans(context),
                ),
              ],
            ),
          ),
          bottomNavigationBar: _buildBottomBar(),
        ),
      ),
    );
  }

  Widget _buildHeader({required double topPadding}) {
    return Container(
      color: HalalLensColors.primary,
      padding: EdgeInsets.fromLTRB(20, topPadding, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Semantics(
                image: true,
                label: 'HalalScans logo',
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: HalalLensColors.gold,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SvgPicture.string(
                    _logoMarkSvg,
                    width: 30,
                    height: 30,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Text('HalalScans', style: HalalLensTextStyles.homeBrand),
              const Spacer(),
              Semantics(
                button: true,
                label: 'Profile',
                child: Material(
                  color: const Color(0xFF124239),
                  shape: const CircleBorder(
                    side: BorderSide(color: Color(0xFF3D675E)),
                  ),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _openProfile,
                    child: const SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(
                        Icons.person_outline_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text.rich(
            TextSpan(
              children: [
                TextSpan(text: 'Check it before\n'),
                TextSpan(text: 'you '),
                TextSpan(
                  text: 'eat it.',
                  style: TextStyle(color: HalalLensColors.gold),
                ),
              ],
            ),
            style: HalalLensTextStyles.homeHeadline,
          ),
          const SizedBox(height: 20),
          Semantics(
            button: true,
            label: 'Search by product name',
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: _openSearch,
                child: const SizedBox(
                  height: 54,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 18),
                    child: Row(
                      children: [
                        Icon(
                          Icons.search_rounded,
                          color: HalalLensColors.primary,
                          size: 20,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Search by product name',
                              style: HalalLensTextStyles.homeSearch,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentScans(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: HalalLensColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Obx(() {
        final scans = _newestScans();
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Recent scans',
                style: HalalLensTextStyles.homeSection,
              ),
              const SizedBox(height: 12),
              if (scans.isEmpty)
                _buildEmptyState()
              else
                ...scans.map(
                  (scan) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _buildScanRow(context, scan),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  List<Map<String, dynamic>> _newestScans() {
    final scans = controller.filteredProducts.toList();
    scans.sort((a, b) {
      final aTime = DateTime.tryParse(a['timestamp']?.toString() ?? '');
      final bTime = DateTime.tryParse(b['timestamp']?.toString() ?? '');
      if (aTime == null) return bTime == null ? 0 : 1;
      if (bTime == null) return -1;
      return bTime.compareTo(aTime);
    });
    return scans.take(5).toList();
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _HomeSvgIcon(svg: _scanIconSvg, size: 56),
          SizedBox(height: 12),
          Text(
            'Point your camera at a barcode.\nNo sign-up needed.',
            textAlign: TextAlign.center,
            style: HalalLensTextStyles.homeEmpty,
          ),
        ],
      ),
    );
  }

  Widget _buildScanRow(BuildContext context, Map<String, dynamic> scan) {
    final barcode = scan['barcode']?.toString() ?? '';
    final timestamp = DateTime.tryParse(scan['timestamp']?.toString() ?? '');
    final status = _statusFor(scan['subtitle']?.toString() ?? '');
    final name = scan['title']?.toString().trim();
    final imageUrl = scan['image']?.toString() ?? '';

    return GestureDetector(
      onLongPress: () => _showDeleteOption(
        controller.recentlyScanned.indexOf(scan),
        name == null || name.isEmpty ? 'product' : name,
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: barcode.isEmpty
              ? null
              : () => controller.openProductDetail(barcode),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: HalalLensColors.border),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: imageUrl.isEmpty
                        ? _imagePlaceholder()
                        : Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => _imagePlaceholder(),
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name == null || name.isEmpty ? 'Unknown product' : name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: HalalLensTextStyles.homeProductName,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _timeLabel(context, timestamp),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: HalalLensTextStyles.homeProductTime,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _buildStatusChip(status),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: HalalLensColors.background,
      alignment: Alignment.center,
      child: const Icon(
        Icons.fastfood_outlined,
        color: HalalLensColors.neutral,
        size: 22,
      ),
    );
  }

  String _timeLabel(BuildContext context, DateTime? timestamp) {
    if (timestamp == null) return 'Recently scanned';
    final localTime = timestamp.toLocal();
    if (DateUtils.isSameDay(localTime, DateTime.now())) {
      return MaterialLocalizations.of(
        context,
      ).formatTimeOfDay(TimeOfDay.fromDateTime(localTime));
    }
    return MaterialLocalizations.of(context).formatShortDate(localTime);
  }

  Widget _buildStatusChip(_ScanStatus status) {
    return Semantics(
      label: status.label,
      child: Container(
        constraints: const BoxConstraints(minHeight: 28),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: status.color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          status.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: HalalLensTextStyles.homeStatus.copyWith(color: status.color),
        ),
      ),
    );
  }

  _ScanStatus _statusFor(String value) {
    final status = value.toLowerCase().replaceAll('_', ' ').trim();
    if (status.contains('labelled halal')) {
      return const _ScanStatus('Labelled halal', HalalLensColors.success);
    }
    if (status.contains('haram')) {
      return const _ScanStatus('Haram', HalalLensColors.error);
    }
    if (status.contains('doubtful') || status.contains('mushbooh')) {
      return const _ScanStatus('Doubtful', Color(0xFFB77C17));
    }
    return const _ScanStatus('Not verified', HalalLensColors.neutral);
  }

  Widget _buildBottomBar() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: HalalLensColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Row(
            children: [
              SizedBox(
                width: 60,
                height: 56,
                child: _buildNavItem(
                  label: 'Home',
                  svg: _homeIconSvg,
                  selected: true,
                  onTap: () {},
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: _buildScanButton()),
              const SizedBox(width: 12),
              SizedBox(
                width: 60,
                height: 56,
                child: _buildNavItem(
                  label: 'History',
                  svg: _historyIconSvg,
                  onTap: _openHistory,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required String label,
    required String svg,
    required VoidCallback onTap,
    bool selected = false,
  }) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _HomeSvgIcon(svg: svg, size: 22),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: selected
                      ? HalalLensTextStyles.homeTabActive
                      : HalalLensTextStyles.homeTabInactive,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScanButton() {
    return Semantics(
      button: true,
      label: 'Scan barcode',
      child: Material(
        color: HalalLensColors.gold,
        borderRadius: BorderRadius.circular(30),
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: controller.scanAction,
          child: SizedBox(
            height: 60,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const _HomeSvgIcon(svg: _scanIconSvg, size: 24),
                    const SizedBox(width: 10),
                    Text(
                      'Scan barcode',
                      style: HalalLensTextStyles.homeScanAction,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openSearch() {
    final searchController = Get.put(home_search.SearchController());
    Get.to(() => const SearchScreen(), transition: Transition.fadeIn);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      searchController.searchFocusNode.requestFocus();
    });
  }

  void _openHistory() {
    Get.to(
      () => const HistoryScreen(),
      transition: Transition.leftToRightWithFade,
    );
  }

  void _openProfile() {
    if (FirebaseAuth.instance.currentUser == null) {
      _showGuestProfile();
      return;
    }

    Get.to(() => const AccountScreen(), transition: Transition.rightToLeft);
  }

  void _showGuestProfile() {
    Get.bottomSheet<void>(
      SafeArea(
        top: false,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          decoration: const BoxDecoration(
            color: HalalLensColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: HalalLensColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Guest profile',
                style: HalalLensTextStyles.guestProfileTitle,
              ),
              const SizedBox(height: 8),
              const Text(
                'You are using HalalScans as a guest. Sign in to access your account profile and favorites.',
                style: HalalLensTextStyles.guestProfileBody,
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: () {
                    Get.back<void>();
                    AuthFlowController.requireAuthentication(
                      const AuthFlowRequest(action: ProtectedAction.account),
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: HalalLensColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('Sign in'),
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _showDeleteOption(int index, String title) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Remove Product?'),
        content: Text(
          'Do you want to remove "$title" from your recently scanned list?',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.removeScannedProduct(index);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: HalalLensColors.error,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }
}

class _HomeSvgIcon extends StatelessWidget {
  const _HomeSvgIcon({required this.svg, required this.size});

  final String svg;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.string(
      svg,
      width: size,
      height: size,
      excludeFromSemantics: true,
    );
  }
}

class _ScanStatus {
  const _ScanStatus(this.label, this.color);

  final String label;
  final Color color;
}
