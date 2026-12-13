import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';

class CheckoutSectionTitle extends StatelessWidget {
  final String title;

  const CheckoutSectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
    );
  }
}

class CheckoutSummaryRow extends StatelessWidget {
  final String label;
  final double value;
  final bool bold;
  final Color? color;

  const CheckoutSummaryRow(
    this.label,
    this.value, {
    super.key,
    this.bold = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.bodyMedium.copyWith(
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      color: color,
    );

    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text('${value.toStringAsFixed(0)} ر.ي', style: style),
        ],
      ),
    );
  }
}
