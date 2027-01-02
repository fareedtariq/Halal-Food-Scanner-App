import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_routes.dart';
import '../../../utils/constants/design_tokens.dart';
import '../../../widgets/design/design_widgets.dart';
import '../../authentication/controller/auth_flow_controller.dart';
import '../../authentication/controller/auth_flow_policy.dart';
import '../../authentication/models/user_model.dart';
import '../controller/account_controller.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AccountController());
    return Scaffold(
      backgroundColor: DesignTokens.background,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(color: DesignTokens.forest),
            );
          }
          return AccountContent(
            user: controller.user.value,
            isLoggingOut: controller.isLoggingOut.value,
            onContinue: () => AuthFlowController.requireAuthentication(
              const AuthFlowRequest(action: ProtectedAction.account),
            ),
            onFavorites: () {
              if (controller.user.value == null) {
                AuthFlowController.requireAuthentication(
                  const AuthFlowRequest(action: ProtectedAction.favorites),
                );
              } else {
                Get.toNamed(AppRoutes.favorites);
              }
            },
            onMeanings: () => Get.toNamed(AppRoutes.meanings),
            onHelp: () => Get.toNamed(AppRoutes.help),
            onPrivacy: () => Get.toNamed(AppRoutes.privacy),
            onLogout: controller.logout,
          );
        }),
      ),
    );
  }
}

class AccountContent extends StatelessWidget {
  const AccountContent({
    super.key,
    required this.user,
    required this.isLoggingOut,
    required this.onContinue,
    required this.onFavorites,
    required this.onMeanings,
    required this.onHelp,
    required this.onPrivacy,
    required this.onLogout,
  });

  final UserModel? user;
  final bool isLoggingOut;
  final VoidCallback onContinue;
  final VoidCallback onFavorites;
  final VoidCallback onMeanings;
  final VoidCallback onHelp;
  final VoidCallback onPrivacy;
  final VoidCallback onLogout;

  bool get isSignedIn => user != null;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: const DesignPageHeader(title: 'Profile'),
      ),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            if (isSignedIn)
              _SignedInCard(user: user!)
            else
              _GuestCard(onContinue: onContinue),
            const SizedBox(height: 12),
            if (isSignedIn) ...[
              _ProfileLink(
                title: 'Favorites',
                subtitle: 'Products you saved',
                onTap: onFavorites,
              ),
              const SizedBox(height: 12),
            ],
            _ProfileLink(
              title: 'What the results mean',
              subtitle: 'Haram, Doubtful and more',
              onTap: onMeanings,
            ),
            if (!isSignedIn) ...[
              const SizedBox(height: 12),
              _ProfileLink(
                title: 'Help and feedback',
                subtitle: 'Questions or a wrong result',
                onTap: onHelp,
              ),
              const SizedBox(height: 12),
              _ProfileLink(
                title: 'Privacy',
                subtitle: 'What the app stores',
                onTap: onPrivacy,
              ),
            ],
          ],
        ),
      ),
      if (isSignedIn)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: OutlinedButton(
              onPressed: isLoggingOut ? null : onLogout,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFB63D34),
                backgroundColor: DesignTokens.card,
                side: BorderSide.none,
                shape: const StadiumBorder(),
              ),
              child: isLoggingOut
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFFB63D34),
                      ),
                    )
                  : const Text(
                      'Log out',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ),
    ],
  );
}

class _GuestCard extends StatelessWidget {
  const _GuestCard({required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    height: 176,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: DesignTokens.forest,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'You are a guest',
          style: TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Sign in to set up your profile. Scanning works without it.',
          maxLines: 2,
          style: TextStyle(
            color: Color(0xFFC9DDD6),
            fontSize: 14,
            height: 20 / 14,
          ),
        ),
        const SizedBox(height: 11),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: onContinue,
            style: ElevatedButton.styleFrom(
              backgroundColor: DesignTokens.gold,
              foregroundColor: DesignTokens.forest,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26),
              ),
            ),
            child: const Text(
              'Continue with phone',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ],
    ),
  );
}

class _SignedInCard extends StatelessWidget {
  const _SignedInCard({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final name = '${user.firstName} ${user.lastName}'.trim();
    final displayName = name.isEmpty ? user.phone : name;
    final details = [
      if (user.city.trim().isNotEmpty) user.city.trim(),
      _maskPhone(user.phone),
    ].where((part) => part.isNotEmpty).join(' · ');

    return Container(
      height: 88,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: DesignTokens.forest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            displayName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            details,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  static String _maskPhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length <= 10) return phone;
    return '+${digits.substring(0, digits.length - 10)} ••• ••• ${digits.substring(digits.length - 4)}';
  }
}

class _ProfileLink extends StatelessWidget {
  const _ProfileLink({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '$title, $subtitle',
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: DesignCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12.5),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: DesignTokens.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: DesignTokens.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            const DesignIcon(
              'assets/design/icons/chevron-right.svg',
              size: 18,
              color: DesignTokens.text,
            ),
          ],
        ),
      ),
    ),
  );
}
