import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../utils/constants/design_tokens.dart';
import '../../../widgets/design/design_widgets.dart';
import '../controller/otp_controller.dart';

class OtpView extends StatelessWidget {
  const OtpView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OtpController());
    return Obx(
      () => OtpEntryContent(
        phone: _maskPhone(controller.phone),
        otpController: controller.otpController,
        otpFocusNode: controller.otpFocusNode,
        isLoading: controller.isLoading.value,
        canResend: controller.canResend.value,
        resendSeconds: controller.resendTimer.value,
        onChanged: controller.onOtpChanged,
        onVerify: controller.verifyOTP,
        onResend: controller.resendOTP,
      ),
    );
  }

  static String _maskPhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length <= 4) return phone;
    final prefixLength = digits.length - 10;
    if (prefixLength <= 0) {
      return '••• ••• ${digits.substring(digits.length - 4)}';
    }
    return '+${digits.substring(0, prefixLength)} ••• ••• ${digits.substring(digits.length - 4)}';
  }
}

class OtpEntryContent extends StatelessWidget {
  const OtpEntryContent({
    super.key,
    required this.phone,
    required this.otpController,
    required this.otpFocusNode,
    required this.isLoading,
    required this.canResend,
    required this.resendSeconds,
    required this.onChanged,
    required this.onVerify,
    required this.onResend,
    this.onBack,
  });

  final String phone;
  final TextEditingController otpController;
  final FocusNode otpFocusNode;
  final bool isLoading;
  final bool canResend;
  final int resendSeconds;
  final ValueChanged<String> onChanged;
  final VoidCallback onVerify;
  final VoidCallback onResend;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: DesignTokens.background,
    body: SafeArea(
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
                  'Enter the code',
                  style: TextStyle(
                    fontSize: 28,
                    height: 34 / 28,
                    fontWeight: FontWeight.w800,
                    color: DesignTokens.text,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Sent by SMS to $phone.',
                  style: const TextStyle(
                    fontSize: 15,
                    height: 22 / 15,
                    color: DesignTokens.mutedText,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  '6-digit code',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: DesignTokens.text,
                  ),
                ),
                const SizedBox(height: 8),
                Semantics(
                  label: '6-digit verification code',
                  textField: true,
                  child: TextField(
                    controller: otpController,
                    focusNode: otpFocusNode,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    maxLength: 6,
                    obscureText: true,
                    obscuringCharacter: '•',
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    onChanged: onChanged,
                    onSubmitted: (_) => onVerify(),
                    style: const TextStyle(
                      fontSize: 16,
                      letterSpacing: 4,
                      color: DesignTokens.text,
                    ),
                    decoration: InputDecoration(
                      hintText: '••••••',
                      counterText: '',
                      filled: true,
                      fillColor: DesignTokens.card,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 15,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: Color(0xFFAEBBB4)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: DesignTokens.forest,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                canResend
                    ? TextButton(
                        onPressed: isLoading ? null : onResend,
                        style: TextButton.styleFrom(
                          alignment: Alignment.centerLeft,
                          padding: EdgeInsets.zero,
                          foregroundColor: DesignTokens.forest,
                        ),
                        child: const Text(
                          'Resend code',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    : Text(
                        'Resend code in 0:${resendSeconds.toString().padLeft(2, '0')}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: DesignTokens.mutedText,
                        ),
                      ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: DesignPrimaryButton(
              label: 'Verify',
              loading: isLoading,
              onPressed: isLoading ? null : onVerify,
            ),
          ),
        ],
      ),
    ),
  );
}
