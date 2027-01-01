import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../utils/constants/design_tokens.dart';

class DesignIcon extends StatelessWidget {
  const DesignIcon(
    this.asset, {
    super.key,
    this.size = 24,
    this.color,
  });

  final String asset;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    asset,
    width: size,
    height: size,
    fit: BoxFit.contain,
    colorFilter: color == null
        ? null
        : ColorFilter.mode(color!, BlendMode.srcIn),
  );
}

class DesignPrimaryButton extends StatelessWidget {
  const DesignPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.height = 56,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: height,
    child: ElevatedButton(
      onPressed: loading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: DesignTokens.gold,
        foregroundColor: DesignTokens.forest,
        disabledBackgroundColor: DesignTokens.gold.withValues(alpha: 0.65),
        elevation: 0,
        shape: const StadiumBorder(),
      ),
      child: loading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                color: DesignTokens.forest,
                strokeWidth: 2,
              ),
            )
          : Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
    ),
  );
}

class DesignBackButton extends StatelessWidget {
  const DesignBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Back',
    onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
    padding: EdgeInsets.zero,
    constraints: const BoxConstraints.tightFor(width: 28, height: 36),
    icon: const DesignIcon(
      'assets/design/icons/back.svg',
      size: 20,
      color: DesignTokens.text,
    ),
  );
}

class DesignPageHeader extends StatelessWidget {
  const DesignPageHeader({
    super.key,
    required this.title,
    this.onBack,
  });

  final String title;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      DesignBackButton(onPressed: onBack),
      const SizedBox(width: 16),
      Expanded(
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: DesignTokens.text,
          ),
        ),
      ),
    ],
  );
}

class DesignCard extends StatelessWidget {
  const DesignCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: DesignTokens.card,
      borderRadius: BorderRadius.circular(14),
    ),
    child: child,
  );
}

class DesignStatusBadge extends StatelessWidget {
  const DesignStatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final normalized = status.toLowerCase();
    final (label, color, background) = switch (normalized) {
      final value when value.contains('haram') => (
        'Haram',
        const Color(0xFF9B342B),
        DesignTokens.haram,
      ),
      final value when value.contains('doubt') || value.contains('masbooh') => (
        'Doubtful',
        const Color(0xFF8A5D00),
        DesignTokens.doubtful,
      ),
      final value when value.contains('halal') || value.contains('certified') => (
        'Labelled halal',
        const Color(0xFF17633D),
        DesignTokens.labeledHalal,
      ),
      _ => (
        'Not verified',
        DesignTokens.mutedText,
        DesignTokens.notVerified,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class DesignTextField extends StatelessWidget {
  const DesignTextField({
    super.key,
    this.controller,
    this.hintText,
    this.labelText,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.maxLength,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.autofillHints,
    this.prefix,
    this.obscureText = false,
    this.focusNode,
    this.textInputAction,
    this.readOnly = false,
  });

  class DesignBottomNavigation extends StatelessWidget {
    const DesignBottomNavigation({
      super.key,
      required this.onHome,
      required this.onScan,
      required this.onHistory,
      this.historySelected = false,
    });

    final VoidCallback onHome;
    final VoidCallback onScan;
    final VoidCallback onHistory;
    final bool historySelected;

    @override
    Widget build(BuildContext context) {
      final bottomInset = MediaQuery.paddingOf(context).bottom;
      return Container(
        height: 96,
        padding: EdgeInsets.only(bottom: bottomInset),
        decoration: const BoxDecoration(
          color: DesignTokens.card,
          border: Border(top: BorderSide(color: Color(0xFFDCE3DE))),
        ),
        child: Row(
          children: [
            Expanded(
              child: _NavItem(
                asset: 'assets/design/icons/home.svg',
                label: 'Home',
                selected: !historySelected,
                onPressed: onHome,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: SizedBox(
                width: 214,
                height: 60,
                child: ElevatedButton(
                  onPressed: onScan,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DesignTokens.gold,
                    foregroundColor: DesignTokens.forest,
                    elevation: 0,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      DesignIcon(
                        'assets/design/icons/scan-medium.svg',
                        size: 20,
                        color: DesignTokens.forest,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Scan barcode',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: _NavItem(
                asset: 'assets/design/icons/history.svg',
                label: 'History',
                selected: historySelected,
                onPressed: onHistory,
              ),
            ),
          ],
        ),
      );
    }
  }

  class _NavItem extends StatelessWidget {
    const _NavItem({
      required this.asset,
      required this.label,
      required this.selected,
      required this.onPressed,
    });

    final String asset;
    final String label;
    final bool selected;
    final VoidCallback onPressed;

    @override
    Widget build(BuildContext context) => Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onPressed,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            DesignIcon(
              asset,
              size: 20,
              color: selected ? DesignTokens.forest : DesignTokens.mutedText,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                color: selected ? DesignTokens.forest : DesignTokens.mutedText,
              ),
            ),
          ],
        ),
      ),
    );
  });

  final TextEditingController? controller;
  final String? hintText;
  final String? labelText;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;
  final Widget? prefix;
  final bool obscureText;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final bool readOnly;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    focusNode: focusNode,
    keyboardType: keyboardType,
    textCapitalization: textCapitalization,
    textInputAction: textInputAction,
    maxLength: maxLength,
    inputFormatters: inputFormatters,
    onChanged: onChanged,
    onSubmitted: onSubmitted,
    autofillHints: autofillHints,
    obscureText: obscureText,
    readOnly: readOnly,
    style: const TextStyle(fontSize: 15, color: DesignTokens.text),
    decoration: InputDecoration(
      labelText: labelText,
      hintText: hintText,
      prefix: prefix,
      counterText: '',
      filled: true,
      fillColor: DesignTokens.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFB7C4BF)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: DesignTokens.forest, width: 1.5),
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
