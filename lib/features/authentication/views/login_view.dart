import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import '../../../utils/constants/design_tokens.dart';
import '../../../widgets/design/design_widgets.dart';
import '../controller/auth_flow_controller.dart';
import '../controller/auth_flow_policy.dart';
import '../controller/login_controller.dart';
import 'phone_number_field.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LoginController());
    final request = AuthFlowController.requestFrom(Get.arguments);
    final title = switch (request?.action) {
      ProtectedAction.favorite => 'Sign in to save this product',
      ProtectedAction.productSubmission => 'Sign in to submit a product',
      _ => 'Sign in',
    };

    return Obx(
      () => PhoneEntryContent(
        title: title,
        phoneController: controller.phoneController,
        isLoading: controller.isLoading.value,
        onPhoneChanged: controller.onPhoneNumberChanged,
        onSend: controller.sendOTP,
      ),
    );
  }
}

class PhoneEntryContent extends StatelessWidget {
  const PhoneEntryContent({
    super.key,
    required this.title,
    required this.phoneController,
    required this.isLoading,
    required this.onPhoneChanged,
    required this.onSend,
    this.onBack,
  });

  final String title;
  final TextEditingController phoneController;
  final bool isLoading;
  final ValueChanged<PhoneNumber> onPhoneChanged;
  final VoidCallback onSend;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: DesignTokens.background,
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 23, 20, 0),
            child: Row(children: [DesignBackButton(onPressed: onBack)]),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 24,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                    color: DesignTokens.text,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'We will send a code by SMS. Standard SMS charges may apply.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: DesignTokens.mutedText,
                  ),
                ),
                const SizedBox(height: 36),
                Container(
                  height: 58,
                  decoration: BoxDecoration(
                    color: DesignTokens.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFB7C4BF)),
                  ),
                  child: PhoneNumberField(
                    controller: phoneController,
                    onInputChanged: onPhoneChanged,
                    scaleWidth: (value) => value,
                    scaleHeight: (value) => value,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: DesignPrimaryButton(
              label: 'Send code',
              loading: isLoading,
              onPressed: isLoading ? null : onSend,
            ),
          ),
        ],
      ),
    ),
  );
}
