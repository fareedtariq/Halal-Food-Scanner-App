import 'package:flutter/material.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import '../../../widgets/halal_lens_ui.dart';

class PhoneNumberField extends StatelessWidget {
  const PhoneNumberField({
    super.key,
    required this.controller,
    required this.onInputChanged,
    required this.scaleWidth,
    required this.scaleHeight,
  });

  final TextEditingController controller;
  final ValueChanged<PhoneNumber> onInputChanged;
  final double Function(double) scaleWidth;
  final double Function(double) scaleHeight;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Phone number with country code',
      textField: true,
      child: InternationalPhoneNumberInput(
        onInputChanged: onInputChanged,
        selectorConfig: const SelectorConfig(
          selectorType: PhoneInputSelectorType.BOTTOM_SHEET,
          showFlags: true,
          useEmoji: true,
          useBottomSheetSafeArea: true,
        ),
        initialValue: PhoneNumber(isoCode: 'PK'),
        textFieldController: controller,
        keyboardType: TextInputType.phone,
        keyboardAction: TextInputAction.done,
        formatInput: false,
        maxLength: 15,
        ignoreBlank: true,
        autoValidateMode: AutovalidateMode.disabled,
        autofillHints: const [AutofillHints.telephoneNumber],
        selectorTextStyle: TextStyle(
          fontFamily: 'Plus Jakarta Sans',
          fontSize: scaleWidth(16),
          fontWeight: FontWeight.w600,
          color: HalalLensColors.textPrimary,
        ),
        textStyle: TextStyle(
          fontFamily: 'Plus Jakarta Sans',
          fontSize: scaleWidth(17),
          fontWeight: FontWeight.w500,
          color: HalalLensColors.textPrimary,
        ),
        hintText: 'Enter phone number',
        inputBorder: InputBorder.none,
        inputDecoration: InputDecoration(
          labelText: 'Phone number',
          floatingLabelBehavior: FloatingLabelBehavior.always,
          hintText: 'Enter phone number',
          hintStyle: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            color: HalalLensColors.textSecondary,
            fontSize: scaleWidth(15),
          ),
          border: InputBorder.none,
          counterText: '',
          contentPadding: EdgeInsets.symmetric(
            horizontal: scaleWidth(10),
            vertical: scaleHeight(18),
          ),
        ),
      ),
    );
  }
}
