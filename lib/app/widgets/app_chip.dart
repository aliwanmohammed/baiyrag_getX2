import 'package:kafo_hypermarket/core/design_system/tokens/app_visual_tokens.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class AppChip extends StatelessWidget {
  final String text;

  const AppChip({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppVisualRadii.n30),
      ),
      child: Text(
        text,
        style: AppTypography.bodySmall.copyWith(
          color: AppMaterialColors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
