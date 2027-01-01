import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:halal_scanner/features/onboarding/controller/onboarding_controller.dart';
import '../../../utils/constants/design_tokens.dart';
import '../../../widgets/design/design_widgets.dart';

class OnboardingView extends StatelessWidget {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OnboardingController());

    return Scaffold(
      backgroundColor: DesignTokens.forest,
      body: SafeArea(
        child: Obx(
          () => Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: controller.isCompleting.value
                      ? null
                      : controller.completeOnboarding,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                  ),
                  child: const Text(
                    'Skip',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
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
                    ),
                    _OnboardingArtwork(secondPage: true),
                    _OnboardingArtwork(
                      asset: 'assets/design/icons/onboarding-camera.svg',
                      width: 200,
                      height: 170,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: List.generate(
                        3,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          margin: const EdgeInsets.only(right: 6),
                          width: controller.currentPage.value == index ? 12 : 4,
                          height: 4,
                          decoration: BoxDecoration(
                            color: controller.currentPage.value == index
                                ? DesignTokens.gold
                                : const Color(0xFF51605B),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      _titles[controller.currentPage.value],
                      style: const TextStyle(
                        fontSize: 18,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _subtitles[controller.currentPage.value],
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 20),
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
            ],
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
                width: 18,
                height: 70,
                decoration: BoxDecoration(
                  color: colors[index],
                  borderRadius: BorderRadius.circular(12),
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
