import 'package:kafo_hypermarket/core/design_system/tokens/app_visual_tokens.dart';
import 'package:kafo_hypermarket/app/localization/lang.dart';
import 'package:flutter/material.dart';

import '../../../core/design_system/components/app_icon.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/widgets/app_page_header.dart';

/// Placeholder for the customer points area.
///
/// No points business logic or backend contract is introduced until the
/// points API is defined.
class PointsScreen extends StatefulWidget {
  const PointsScreen({super.key});

  @override
  State<PointsScreen> createState() => _PointsScreenState();
}

class _PointsScreenState extends State<PointsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _pulse = CurvedAnimation(
      parent: _animation,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;

    return Scaffold(
      backgroundColor: surface,
      appBar: AppPageHeader(
        title: lang.t('points'),
        showBack: false,
        showBottomBorder: false,
      ),
      body: Center(
        child: AnimatedBuilder(
          animation: _pulse,
          builder: (context, child) {
            final scale = 0.96 + (_pulse.value * 0.06);
            return Transform.scale(
              scale: scale,
              child: child,
            );
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 132,
                height: 132,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: .08),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: .16),
                      blurRadius: 28,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: Center(
                  child: Container(
                    width: 86,
                    height: 86,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary,
                      border:
                          Border.all(color: AppMaterialColors.white, width: 4),
                    ),
                    child: const Center(
                      child: AppIcon(
                        Icons.diamond_outlined,
                        size: AppIconSize.large,
                        color: AppMaterialColors.white,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'سيتم اعتماد خدمة النقاط قريبًا',
                textAlign: TextAlign.center,
                style: AppTypography.titleLarge.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'نعمل على تجهيز المزايا والمكافآت\nلتكون متاحة لك قريبًا.',
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.7,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
