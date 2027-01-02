import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/design_tokens.dart';
import '../../../widgets/design/design_widgets.dart';
import '../controller/auth_flow_policy.dart';
import '../controller/profile_controller.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      ProfileSetupContent(controller: Get.put(ProfileController()));
}

class ProfileSetupContent extends StatelessWidget {
  const ProfileSetupContent({
    super.key,
    required this.controller,
    this.onBack,
    this.authRequest,
  });

  final ProfileController controller;
  final VoidCallback? onBack;
  final AuthFlowRequest? authRequest;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: DesignTokens.background,
    body: SafeArea(
      child: Form(
        key: controller.formKey,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Row(children: [DesignBackButton(onPressed: onBack)]),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                children: [
                  const Text(
                    'Set up your profile',
                    style: TextStyle(
                      fontSize: 28,
                      height: 34 / 28,
                      fontWeight: FontWeight.w800,
                      color: DesignTokens.text,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Just two details. New users only.',
                    style: TextStyle(
                      fontSize: 15,
                      height: 22 / 15,
                      color: DesignTokens.mutedText,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Your name',
                    style: TextStyle(
                      fontSize: 13,
                      height: 15 / 13,
                      fontWeight: FontWeight.w800,
                      color: DesignTokens.text,
                    ),
                  ),
                  const SizedBox(height: 9),
                  SizedBox(
                    height: 54,
                    child: TextFormField(
                      controller: controller.firstNameCtrl,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: _fieldDecoration('Full name'),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Enter your name'
                          : null,
                      style: const TextStyle(
                        fontSize: 16,
                        color: DesignTokens.text,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'City (optional)',
                    style: TextStyle(
                      fontSize: 13,
                      height: 15 / 13,
                      fontWeight: FontWeight.w800,
                      color: DesignTokens.text,
                    ),
                  ),
                  const SizedBox(height: 11),
                  SizedBox(
                    height: 54,
                    child: TextFormField(
                      controller: controller.cityCtrl,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      decoration: _fieldDecoration('Type your city'),
                      style: const TextStyle(
                        fontSize: 15,
                        color: DesignTokens.text,
                      ),
                    ),
                  ),
                  const SizedBox(height: 19),
                  Obx(
                    () => Semantics(
                      button: true,
                      label: 'Use my current location',
                      child: TextButton(
                        onPressed: controller.isUsingLocation.value
                            ? null
                            : controller.useCurrentLocation,
                        style: TextButton.styleFrom(
                          alignment: Alignment.centerLeft,
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 44),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          foregroundColor: DesignTokens.forest,
                        ),
                        child: Text(
                          controller.isUsingLocation.value
                              ? 'Getting your location…'
                              : 'Use my current location',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              child: Obx(
                () => DesignPrimaryButton(
                  label:
                      (authRequest ?? controller.authRequest)?.action ==
                          ProtectedAction.favorite
                      ? 'Save and add favorite'
                      : 'Save profile',
                  loading: controller.isLoading.value,
                  onPressed: controller.isLoading.value
                      ? null
                      : controller.saveAndContinue,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  static InputDecoration _fieldDecoration(String hint) => InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: DesignTokens.card,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFFAEBBB4)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: DesignTokens.forest, width: 1.5),
    ),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
  );
}
