import 'package:kafo_hypermarket/core/design_system/tokens/app_visual_tokens.dart';
import 'package:flutter/material.dart';

import 'package:kafo_hypermarket/core/design_system/tokens/app_colors.dart';
import '../design_system/components/feedback/app_loading.dart';

export '../design_system/components/feedback/app_loading.dart'
    show AppLoadingType, AppLoading;

// ════════════════════════════════════════════════════════════
// Legacy APIs - Maintained for backward compatibility
// ════════════════════════════════════════════════════════════

// LoadingWidget — Page loading
/// يُستخدم لتحميل صفحة كاملة أو قسم كبير.
class LoadingWidget extends StatelessWidget {
  final String? message;
  const LoadingWidget({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AppLoading(
        type: AppLoadingType.ring,
        message: message,
      ),
    );
  }
}

// InlineLoadingWidget — Loading صغير داخل صف أو بطاقة
class InlineLoadingWidget extends StatelessWidget {
  final double size;
  final Color? color;

  const InlineLoadingWidget({
    super.key,
    this.size = 18,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AppLoading(
      type: AppLoadingType.dots,
      size: size,
      color: color ?? Theme.of(context).colorScheme.primary,
    );
  }
}

// AppLoadingButton — زر بداخله loading indicator
/// استخدم هذا بدلاً من تعطيل الزر فقط.
/// يُبدّل نص الزر بـ loading indicator أثناء العملية.
class AppLoadingButton extends StatelessWidget {
  final String label;
  final String? loadingLabel;
  final bool isLoading;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double height;
  final double? width;
  final EdgeInsetsGeometry? padding;

  const AppLoadingButton({
    super.key,
    required this.label,
    required this.isLoading,
    this.onPressed,
    this.loadingLabel,
    this.backgroundColor,
    this.foregroundColor,
    this.height = 50,
    this.width,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: width ?? double.infinity,
      child: FilledButton(
        onPressed: isLoading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: backgroundColor ?? AppColors.primary,
          foregroundColor: foregroundColor ?? AppMaterialColors.white,
          disabledBackgroundColor:
              (backgroundColor ?? AppColors.primary).withValues(alpha: 0.7),
          disabledForegroundColor: AppMaterialColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppVisualRadii.n12),
          ),
          padding: padding ?? const EdgeInsets.symmetric(horizontal: 20),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: isLoading
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AppLoading(
                      type: AppLoadingType.bars,
                      size: 20,
                      color: AppMaterialColors.white,
                    ),
                    if (loadingLabel != null) ...[
                      const SizedBox(width: 10),
                      Text(
                        loadingLabel!,
                        style: const TextStyle(
                          fontSize: AppVisualFontSizes.n14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                )
              : Text(
                  label,
                  key: const ValueKey('label'),
                  style: const TextStyle(
                    fontSize: AppVisualFontSizes.n15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
      ),
    );
  }
}
