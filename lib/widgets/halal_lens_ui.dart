import 'package:flutter/material.dart';

class HalalLensColors {
  HalalLensColors._();

  static const primary = Color(0xFF08302A);
  static const darkGreen = Color(0xFF0D413A);
  static const gold = Color(0xFFF2B84B);
  static const success = Color(0xFF26714D);
  static const warning = Color(0xFFB77C17);
  static const error = Color(0xFFB83B34);
  static const neutral = Color(0xFF51605B);
  static const background = Color(0xFFF4F6F3);
  static const surface = Colors.white;
  static const textPrimary = Color(0xFF12201C);
  static const textSecondary = Color(0xFF51605B);
  static const border = Color(0xFFDCE3DE);
  static const headerControl = Color(0xFF124239);
  static const headerControlBorder = Color(0xFF3D675E);
  static const avatarSurface = Color(0xFFE7F2EB);
}

class HalalLensTextStyles {
  HalalLensTextStyles._();

  static const homeBrand = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    color: Colors.white,
    fontSize: 17,
    fontWeight: FontWeight.w800,
    fontVariations: [FontVariation('wght', 800)],
  );
  static const homeHeadline = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    color: Colors.white,
    fontSize: 34,
    height: 40 / 34,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.8,
    fontVariations: [FontVariation('wght', 800)],
  );
  static const homeSearch = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    color: HalalLensColors.neutral,
    fontSize: 15,
    fontWeight: FontWeight.w500,
    fontVariations: [FontVariation('wght', 500)],
  );
  static const homeSection = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    color: HalalLensColors.textPrimary,
    fontSize: 17,
    fontWeight: FontWeight.w800,
    fontVariations: [FontVariation('wght', 800)],
  );
  static const homeEmpty = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    color: HalalLensColors.textSecondary,
    fontSize: 14,
    height: 21 / 14,
    fontWeight: FontWeight.w500,
    fontVariations: [FontVariation('wght', 500)],
  );
  static const homeProductName = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    color: HalalLensColors.textPrimary,
    fontSize: 14,
    fontWeight: FontWeight.w800,
    fontVariations: [FontVariation('wght', 800)],
  );
  static const homeProductTime = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    color: HalalLensColors.textSecondary,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    fontVariations: [FontVariation('wght', 500)],
  );
  static const homeStatus = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    fontSize: 11,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
  );
  static const homeTabActive = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    color: HalalLensColors.primary,
    fontSize: 12,
    fontWeight: FontWeight.w800,
    fontVariations: [FontVariation('wght', 800)],
  );
  static const homeTabInactive = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    color: HalalLensColors.textSecondary,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
  );
  static const homeScanAction = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    color: HalalLensColors.primary,
    fontSize: 17,
    fontWeight: FontWeight.w800,
    fontVariations: [FontVariation('wght', 800)],
  );
  static const guestProfileTitle = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    color: HalalLensColors.textPrimary,
    fontSize: 20,
    fontWeight: FontWeight.w800,
    fontVariations: [FontVariation('wght', 800)],
  );
  static const guestProfileBody = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    color: HalalLensColors.textSecondary,
    fontSize: 14,
    height: 1.5,
    fontWeight: FontWeight.w500,
    fontVariations: [FontVariation('wght', 500)],
  );
}

class HalalLensTheme {
  HalalLensTheme._();

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    fontFamily: 'Plus Jakarta Sans',
    scaffoldBackgroundColor: HalalLensColors.background,
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: HalalLensColors.primary,
          surface: HalalLensColors.surface,
        ).copyWith(
          primary: HalalLensColors.primary,
          secondary: HalalLensColors.gold,
          error: HalalLensColors.error,
        ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        color: HalalLensColors.textPrimary,
        fontSize: 24,
        fontWeight: FontWeight.w700,
      ),
      titleLarge: TextStyle(
        color: HalalLensColors.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: TextStyle(
        color: HalalLensColors.textPrimary,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      bodyMedium: TextStyle(color: HalalLensColors.textPrimary, fontSize: 14),
      bodySmall: TextStyle(color: HalalLensColors.textSecondary, fontSize: 12),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: HalalLensColors.background,
      foregroundColor: HalalLensColors.textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: HalalLensColors.textPrimary,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: HalalLensColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: HalalLensColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: HalalLensColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: HalalLensColors.primary,
          width: 1.5,
        ),
      ),
    ),
  );
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: HalalLensColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 3),
                Text(
                  subtitle!,
                  style: const TextStyle(
                    color: HalalLensColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: HalalLensColors.primary,
              visualDensity: VisualDensity.compact,
            ),
            child: Text(
              actionLabel!,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
      ],
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: expanded ? double.infinity : null,
      height: 52,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: HalalLensColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: HalalLensColors.primary.withOpacity(0.65),
          disabledForegroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isLoading) ...[
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
            ] else if (icon != null) ...[
              Icon(icon, size: 19),
              const SizedBox(width: 9),
            ],
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.imageUrl,
    this.size = 72,
    this.fit = BoxFit.contain,
    this.backgroundColor = const Color(0xFFF3F6F4),
    this.borderRadius = 16,
  });

  final String imageUrl;
  final double size;
  final BoxFit fit;
  final Color backgroundColor;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: imageUrl.trim().isEmpty
          ? const _ProductImagePlaceholder()
          : Image.network(
              imageUrl,
              fit: fit,
              errorBuilder: (context, error, stackTrace) =>
                  const _ProductImagePlaceholder(),
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: HalalLensColors.primary,
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _ProductImagePlaceholder extends StatelessWidget {
  const _ProductImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(
        Icons.inventory_2_outlined,
        color: HalalLensColors.neutral,
        size: 28,
      ),
    );
  }
}

class HalalStatusBadge extends StatelessWidget {
  const HalalStatusBadge({
    super.key,
    required this.status,
    this.label,
    this.compact = false,
  });

  final String status;
  final String? label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final presentation = _statusPresentation(status);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 9 : 11,
        vertical: compact ? 5 : 7,
      ),
      decoration: BoxDecoration(
        color: presentation.color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: presentation.color.withOpacity(0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            presentation.icon,
            size: compact ? 13 : 15,
            color: presentation.color,
          ),
          const SizedBox(width: 5),
          Text(
            label ?? presentation.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: presentation.color,
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  _StatusPresentation _statusPresentation(String value) {
    final normalized = value.trim().toLowerCase();
    if (normalized == 'labelled_halal' ||
        normalized == 'labelled halal' ||
        normalized == 'labeled halal') {
      return const _StatusPresentation(
        label: 'Labelled halal',
        color: HalalLensColors.success,
        icon: Icons.sell_outlined,
      );
    }
    if (normalized == 'haram') {
      return const _StatusPresentation(
        label: 'Haram',
        color: HalalLensColors.error,
        icon: Icons.cancel_rounded,
      );
    }
    if (normalized == 'doubtful' ||
        normalized == 'masbooh' ||
        normalized == 'mushbooh') {
      return const _StatusPresentation(
        label: 'Doubtful',
        color: HalalLensColors.warning,
        icon: Icons.help_outline_rounded,
      );
    }
    return const _StatusPresentation(
      label: 'Not verified',
      color: HalalLensColors.neutral,
      icon: Icons.info_outline_rounded,
    );
  }
}

class _StatusPresentation {
  const _StatusPresentation({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;
}

class VerificationStatusCard extends StatelessWidget {
  const VerificationStatusCard({
    super.key,
    required this.status,
    required this.detail,
    this.updatedText,
  });

  final String status;
  final String detail;
  final String? updatedText;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: HalalLensColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0812201C),
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HalalStatusBadge(
            status: status,
            label:
                status.trim().toLowerCase() == 'unknown' ||
                    status.trim().toLowerCase() == 'not_verified'
                ? 'Not verified'
                : null,
          ),
          const SizedBox(height: 12),
          Text(
            detail,
            style: const TextStyle(
              color: HalalLensColors.textPrimary,
              fontSize: 14,
              height: 1.4,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: HalalLensColors.border),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.public_rounded,
                size: 15,
                color: HalalLensColors.neutral,
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Source: Open Food Facts · not an independent certification',
                  style: TextStyle(
                    color: HalalLensColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          if (updatedText != null) ...[
            const SizedBox(height: 6),
            Text(
              updatedText!,
              style: const TextStyle(
                color: HalalLensColors.textSecondary,
                fontSize: 11,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.name,
    required this.brand,
    required this.imageUrl,
    required this.status,
    required this.onTap,
    this.supportingText,
    this.statusLabel,
    this.nutritionGrade,
  });

  final String name;
  final String brand;
  final String imageUrl;
  final String status;
  final String? supportingText;
  final String? statusLabel;
  final String? nutritionGrade;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: HalalLensColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: HalalLensColors.border),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0B1F2937),
                blurRadius: 16,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              ProductImage(imageUrl: imageUrl, size: 68),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isEmpty ? 'Unknown product' : name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: HalalLensColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    if (brand.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        brand,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: HalalLensColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    if (supportingText != null) ...[
                      const SizedBox(height: 7),
                      Text(
                        supportingText!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: HalalLensColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        HalalStatusBadge(
                          status: status,
                          label: statusLabel,
                          compact: true,
                        ),
                        if (nutritionGrade != null &&
                            nutritionGrade!.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Nutri-Score ${nutritionGrade!.toUpperCase()}',
                              style: const TextStyle(
                                color: HalalLensColors.neutral,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: HalalLensColors.neutral,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFF3D5),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 42, color: HalalLensColors.primary),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: HalalLensColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: HalalLensColors.textSecondary,
                  fontSize: 14,
                  height: 1.45,
                ),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 22),
                PrimaryButton(
                  label: actionLabel!,
                  onPressed: onAction,
                  icon: Icons.qr_code_scanner_rounded,
                  expanded: false,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class LoadingWidget extends StatelessWidget {
  const LoadingWidget({super.key, this.label = 'Loading…'});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 30,
            height: 30,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: HalalLensColors.primary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: const TextStyle(
              color: HalalLensColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class ErrorStateWidget extends StatelessWidget {
  const ErrorStateWidget({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              color: HalalLensColors.neutral,
              size: 42,
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: HalalLensColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: HalalLensColors.textSecondary,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 18),
              TextButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

class SearchBarWidget extends StatelessWidget {
  const SearchBarWidget({
    super.key,
    required this.controller,
    required this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.hintText = 'Search products',
    this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final String hintText;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(
          color: HalalLensColors.textSecondary,
          fontSize: 14,
        ),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: HalalLensColors.primary,
        ),
        suffixIcon: controller.text.isNotEmpty && onClear != null
            ? IconButton(
                onPressed: onClear,
                tooltip: 'Clear search',
                icon: const Icon(Icons.close_rounded),
              )
            : null,
        filled: true,
        fillColor: HalalLensColors.surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: HalalLensColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: HalalLensColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: HalalLensColors.primary,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}

class ScannerHeroCard extends StatelessWidget {
  const ScannerHeroCard({super.key, required this.onScan});

  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [HalalLensColors.primary, Color(0xFF0D413A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3308302A),
            blurRadius: 22,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 520;
          final copy = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Text(
                  'PRODUCT CHECK',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Scan Halal Products',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 9),
              const Text(
                'Review ingredients and available product details before you choose.',
                style: TextStyle(
                  color: Color(0xFFE5F3E9),
                  fontSize: 14,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 48,
                child: FilledButton.icon(
                  onPressed: onScan,
                  style: FilledButton.styleFrom(
                    backgroundColor: HalalLensColors.gold,
                    foregroundColor: HalalLensColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  icon: const Icon(Icons.qr_code_scanner_rounded, size: 20),
                  label: const Text(
                    'Scan now',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          );
          final illustration = Container(
            width: isWide ? 170 : 88,
            height: isWide ? 170 : 88,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.qr_code_2_rounded,
              color: Colors.white,
              size: isWide ? 104 : 54,
            ),
          );

          if (isWide) {
            return Row(
              children: [
                Expanded(child: copy),
                const SizedBox(width: 20),
                illustration,
              ],
            );
          }
          return Stack(
            children: [
              Positioned(
                top: 0,
                right: 0,
                child: Opacity(opacity: 0.32, child: illustration),
              ),
              Padding(padding: const EdgeInsets.only(right: 26), child: copy),
            ],
          );
        },
      ),
    );
  }
}
