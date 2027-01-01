import 'package:flutter/material.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import '../../../utils/constants/design_tokens.dart';

class PhoneNumberField extends StatefulWidget {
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
  State<PhoneNumberField> createState() => _PhoneNumberFieldState();
}

class _PhoneNumberFieldState extends State<PhoneNumberField> {
  String _countryLabel = 'PK +92';

  @override
  void initState() {
    super.initState();
    final digits = widget.controller.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 3 && digits.length <= 10) {
      final formatted = '${digits.substring(0, 3)} ${digits.substring(3)}';
      widget.controller.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
  }

  void _onInputChanged(PhoneNumber number) {
    final isoCode = number.isoCode?.toUpperCase();
    final dialCode = number.dialCode;
    if (isoCode != null && dialCode != null && dialCode.isNotEmpty) {
      setState(() => _countryLabel = '$isoCode $dialCode');
    }
    widget.onInputChanged(number);
  }

  @override
  Widget build(BuildContext context) {
    final width = widget.scaleWidth;
    final height = widget.scaleHeight;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFB7C4BF)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: width(94)),
          child: Text(
            'Phone number',
            style: TextStyle(
              color: DesignTokens.text,
              fontSize: width(12),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        SizedBox(height: height(9)),
        Semantics(
          label: 'Phone number with country code',
          textField: true,
          container: true,
          explicitChildNodes: true,
          child: SizedBox(
            height: height(54),
            child: Stack(
              children: [
                InternationalPhoneNumberInput(
                  onInputChanged: _onInputChanged,
                  selectorConfig: const SelectorConfig(
                    selectorType: PhoneInputSelectorType.BOTTOM_SHEET,
                    showFlags: false,
                    useEmoji: false,
                    leadingPadding: 34,
                    trailingSpace: false,
                    useBottomSheetSafeArea: true,
                  ),
                  initialValue: PhoneNumber(isoCode: 'PK'),
                  textFieldController: widget.controller,
                  keyboardType: TextInputType.phone,
                  keyboardAction: TextInputAction.done,
                  formatInput: true,
                  maxLength: 15,
                  ignoreBlank: true,
                  autoValidateMode: AutovalidateMode.disabled,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  selectorTextStyle: const TextStyle(
                    color: Colors.transparent,
                    fontSize: 16,
                  ),
                  textStyle: TextStyle(
                    fontSize: width(17),
                    fontWeight: FontWeight.w500,
                    color: DesignTokens.text,
                  ),
                  spaceBetweenSelectorAndTextField: width(10),
                  hintText: '300 1234567',
                  inputBorder: border,
                  inputDecoration: InputDecoration(
                    hintText: '300 1234567',
                    hintStyle: TextStyle(
                      color: DesignTokens.mutedText,
                      fontSize: width(15),
                    ),
                    filled: true,
                    fillColor: DesignTokens.card,
                    border: border,
                    enabledBorder: border,
                    focusedBorder: border.copyWith(
                      borderSide: const BorderSide(color: DesignTokens.forest),
                    ),
                    counterText: '',
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: width(14),
                      vertical: height(14),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  top: 0,
                  width: width(84),
                  height: height(54),
                  child: IgnorePointer(
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: DesignTokens.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFB7C4BF)),
                      ),
                      child: Text(
                        _countryLabel,
                        style: TextStyle(
                          color: DesignTokens.text,
                          fontSize: width(15),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
