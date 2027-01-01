import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:halal_scanner/features/onboarding/controller/onboarding_controller.dart';
import '../../../utils/constants/design_tokens.dart';
import '../../../widgets/design/design_widgets.dart';

class OnboardingView extends StatelessWidget {
  const OnboardingView({super.key, this.controller});

  final OnboardingController? controller;

  @override
  Widget build(BuildContext context) {
    final OnboardingController controller =
        this.controller ??
        Get.put<OnboardingController>(OnboardingController());

    return Scaffold(
      backgroundColor: DesignTokens.forest,
      body: SafeArea(
        bottom: false,
        child: Obx(
          () => Column(
            children: [
              SizedBox(
                height: 72,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: TextButton(
                      onPressed: controller.isCompleting.value
                          ? null
                          : controller.completeOnboarding,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 8,
                        ),
                      ),
                      child: const Text(
                        'Skip',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: controller.pageController,
                  onPageChanged: controller.onPageChanged,
                  children: const [
                    _OnboardingArtwork(
                      asset: 'assets/design/icons/onboarding-barcode.svg',
                      width: 238,
                      height: 182,
                    ),
                    _OnboardingArtwork(secondPage: true),
                    _OnboardingArtwork(
                      asset: 'assets/design/icons/onboarding-camera.svg',
                      width: 210,
                      height: 175,
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 270,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: List.generate(
                          3,
                          (index) => AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            margin: const EdgeInsets.only(right: 6),
                            width: controller.currentPage.value == index
                                ? 24
                                : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: controller.currentPage.value == index
                                  ? DesignTokens.gold
                                  : const Color(0xFF51605B),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _titles[controller.currentPage.value],
                        style: const TextStyle(
                          fontSize: 32,
                          height: 1.2,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        _subtitles[controller.currentPage.value],
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.5,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      DesignPrimaryButton(
                        label: controller.currentPage.value == 2
                            ? 'Get started'
                            : 'Next',
                        loading: controller.isCompleting.value,
                        onPressed: controller.isCompleting.value
                            ? null
                            : controller.nextPage,
                        height: 56,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _titles = [
  'Scan any barcode',
  'Understand the result',
  'No sign-up needed',
];

const _subtitles = [
  'See the ingredients and halal concerns for packaged food.',
  'Haram, Doubtful, Labelled halal or Not verified. This is a guide, not a halal certificate.',
  'Start scanning now. We ask for your camera only when you scan.',
];

class _OnboardingArtwork extends StatelessWidget {
  const _OnboardingArtwork({
    this.asset,
    this.width = 240,
    this.height = 180,
    this.secondPage = false,
  });

  final String? asset;
  final double width;
  final double height;
  final bool secondPage;

  @override
  Widget build(BuildContext context) {
    if (secondPage) {
      const colors = [
        Color(0xFFE5675B),
        DesignTokens.gold,
        Color(0xFF4FBF85),
        Color(0xFFA7B5AF),
      ];
      return Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var index = 0; index < colors.length; index++) ...[
              if (index > 0) const SizedBox(width: 8),
              Container(
                width: 34,
                height: 140,
                decoration: BoxDecoration(
                  color: colors[index],
                  borderRadius: BorderRadius.circular(17),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return Center(
      child: SvgPicture.asset(
        asset!,
        width: width,
        height: height,
        fit: BoxFit.contain,
      ),
    );
  }
}
