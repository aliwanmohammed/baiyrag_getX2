// Extracted UI components from delivery_order_details_sheet.dart.
part of 'delivery_order_details_sheet.dart';

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({
    required this.status,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: _backgroundColor(status, context),
        borderRadius: BorderRadius.circular(AppVisualRadii.n20),
      ),
      child: Text(
        _label(status),
        style: AppTypography.labelSmall.copyWith(
          color: _foregroundColor(
            status,
            context,
          ),
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  String _label(
    String value,
  ) {
    switch (value) {
      case 'pending':
        return lang.t('pending');

      case 'confirmed':
        return lang.t('confirmed_status');

      case 'processing':
        return lang.t('processing');

      case 'shipped':
        return lang.t('out_for_delivery');

      case 'delivered':
        return lang.t('delivered');

      case 'cancelled':
        return lang.t('cancelled');

      default:
        return value.isEmpty ? lang.t('not_specified') : value;
    }
  }

  Color _backgroundColor(
    String value,
    BuildContext context,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    switch (value) {
      case 'delivered':
        return AppMaterialColors.greenShade50;

      case 'cancelled':
        return colorScheme.errorContainer;

      case 'shipped':
        return colorScheme.primaryContainer;

      case 'processing':
        return AppMaterialColors.orangeShade50;

      case 'confirmed':
        return AppMaterialColors.indigoShade50;

      default:
        return colorScheme.surfaceContainerHighest;
    }
  }

  Color _foregroundColor(
    String value,
    BuildContext context,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    switch (value) {
      case 'delivered':
        return AppMaterialColors.greenShade700;

      case 'cancelled':
        return colorScheme.onErrorContainer;

      case 'shipped':
        return colorScheme.onPrimaryContainer;

      case 'processing':
        return AppMaterialColors.orangeShade700;

      case 'confirmed':
        return AppMaterialColors.indigoShade700;

      default:
        return colorScheme.onSurfaceVariant;
    }
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(
    this.title,
  );

  @override
  Widget build(
    BuildContext context,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(
        bottom: AppSpacing.md,
      ),
      child: Text(
        title,
        style: AppTypography.titleMedium.copyWith(
          fontWeight: FontWeight.bold,
          color: colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isPhone;

  const _InfoRow({
    required this.icon,
    required this.title,
    this.isPhone = false,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(
        bottom: AppSpacing.sm,
      ),
      child: Row(
        children: [
          AppIcon(
            icon,
            color: colorScheme.onSurfaceVariant,
          ),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              title,
              textDirection: isPhone ? TextDirection.ltr : null,
              textAlign: isPhone ? TextAlign.right : null,
              style: AppTypography.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String title;
  final double amount;
  final bool isTotal;
  final bool isDiscount;

  const _PriceRow(
    this.title,
    this.amount, {
    this.isTotal = false,
    this.isDiscount = false,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(
        bottom: AppSpacing.sm,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: isTotal
                ? AppTypography.titleMedium
                    .copyWith(fontWeight: FontWeight.bold)
                : AppTypography.bodyMedium,
          ),
          Text(
            '${amount.toStringAsFixed(2)} ر.س',
            style: isTotal
                ? AppTypography.titleMedium
                    .copyWith(fontWeight: FontWeight.bold)
                : AppTypography.bodyMedium.copyWith(
                    color: isDiscount ? colorScheme.error : null,
                  ),
          ),
        ],
      ),
    );
  }
}

