import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kafo_hypermarket/app/localization/lang.dart';
import 'package:kafo_hypermarket/app/router/app_routes.dart';
import 'package:kafo_hypermarket/core/design_system/tokens/app_visual_tokens.dart';

import '../../../core/config/app_features.dart';
import '../../../core/design_system/components/app_icon.dart';
import '../../../core/design_system/components/feedback/app_empty_state.dart';
import '../../../core/design_system/components/feedback/app_error_state.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_layout.dart';
import '../../../core/design_system/tokens/app_radius.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/points_controller.dart';
import '../models/points_models.dart';

/// Customer loyalty points / wallet.
///
/// States: feature not available yet ("coming soon", the release default
/// until the API is connected) → guest (login prompt) → loading → error →
/// content. See `AppFeatures` for the readiness switch.
class PointsScreen extends StatelessWidget {
  const PointsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppPageHeader(
        title: lang.t('points'),
        showBack: false,
        showBottomBorder: false,
      ),
      body: !AppFeatures.pointsAvailable
          ? const _PointsComingSoon()
          : GetBuilder<AuthController>(
              builder: (auth) =>
                  auth.isLoggedIn || AppFeatures.pointsPreviewWithoutLogin
                      ? const _PointsContent()
                      : const _PointsGuest(),
            ),
    );
  }
}

// ───────────────────────────── states ─────────────────────────────

class _PointsGuest extends StatelessWidget {
  const _PointsGuest();

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: Icons.diamond_outlined,
      title: lang.t('points_login_title'),
      subtitle: lang.t('points_login_body'),
      actionLabel: lang.t('login'),
      onAction: () => context.push(AppRoutes.login),
    );
  }
}

class _PointsContent extends StatelessWidget {
  const _PointsContent();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PointsController>(
      initState: (_) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Get.find<PointsController>().load();
        });
      },
      builder: (points) {
        if (!points.hasData && points.error == null) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!points.hasData) {
          return AppErrorState(
            message: lang.t('points_load_error'),
            onRetry: points.load,
          );
        }

        final summary = points.summary!;
        return RefreshIndicator(
          onRefresh: points.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppLayout.floatingNavClearance,
            ),
            children: [
              if (AppFeatures.pointsUseMockData && !AppFeatures.pointsApiReady)
                const _DemoNotice(),
              _BalanceCard(summary: summary),
              SizedBox(height: AppSpacing.md),
              _StatsRow(summary: summary),
              SizedBox(height: AppSpacing.xl),
              const _HowItWorks(),
              SizedBox(height: AppSpacing.xl),
              _SectionTitle(lang.t('points_history_title')),
              SizedBox(height: AppSpacing.sm),
              if (points.transactions.isEmpty)
                _EmptyHistory()
              else
                for (final tx in points.transactions) _TransactionTile(tx: tx),
            ],
          ),
        );
      },
    );
  }
}

/// Release default until the points API is connected.
class _PointsComingSoon extends StatefulWidget {
  const _PointsComingSoon();

  @override
  State<_PointsComingSoon> createState() => _PointsComingSoonState();
}

class _PointsComingSoonState extends State<_PointsComingSoon>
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
    _pulse = CurvedAnimation(parent: _animation, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, child) => Transform.scale(
          scale: 0.96 + (_pulse.value * 0.06),
          child: child,
        ),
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
                    border: Border.all(color: AppMaterialColors.white, width: 4),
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
              lang.t('points_coming_soon_title'),
              textAlign: TextAlign.center,
              style: AppTypography.titleLarge.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              lang.t('points_coming_soon_body'),
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
                height: 1.7,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────────── pieces ─────────────────────────────

String _money(double value) =>
    '${value.toStringAsFixed(0)} ${lang.t('currency_yer')}';

String _date(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// Numbers with a sign (+85 / −300) must keep their order inside RTL text.
class _LtrText extends StatelessWidget {
  final String text;
  final TextStyle? style;

  const _LtrText(this.text, {this.style});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text(text, style: style),
    );
  }
}

class _DemoNotice extends StatelessWidget {
  const _DemoNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.sm),
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        children: [
          Icon(Icons.science_outlined, size: 16, color: AppPrimitiveColors.warningDark),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              lang.t('points_demo_notice'),
              style: AppTypography.labelSmall.copyWith(
                color: AppPrimitiveColors.warningDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  final PointsSummary summary;

  const _BalanceCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    const onPrimary = AppMaterialColors.white;
    final tierName = lang.t('points_tier_${summary.tierId}');

    return Container(
      padding: EdgeInsets.all(AppSpacing.lg + 4),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: .28),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  lang.t('points_balance_label'),
                  style: AppTypography.labelLarge.copyWith(
                    color: onPrimary.withValues(alpha: .92),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: onPrimary.withValues(alpha: .22),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.workspace_premium_rounded,
                        size: 16, color: onPrimary),
                    SizedBox(width: AppSpacing.xs),
                    Text(
                      tierName,
                      style: AppTypography.labelMedium.copyWith(
                        color: onPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              _LtrText(
                '${summary.balance}',
                style: AppTypography.headlineLarge.copyWith(
                  color: onPrimary,
                  fontSize: 42,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(width: AppSpacing.sm),
              Text(
                lang.t('points_unit'),
                style: AppTypography.titleMedium.copyWith(
                  color: onPrimary.withValues(alpha: .92),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            lang.t('points_worth', {'value': _money(summary.redeemableValue)}),
            style: AppTypography.bodyMedium.copyWith(
              color: onPrimary.withValues(alpha: .92),
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: LinearProgressIndicator(
              value: summary.isTopTier
                  ? 1.0
                  : summary.tierProgress.clamp(0.0, 1.0).toDouble(),
              minHeight: 8,
              backgroundColor: onPrimary.withValues(alpha: .25),
              valueColor: const AlwaysStoppedAnimation<Color>(onPrimary),
            ),
          ),
          SizedBox(height: AppSpacing.sm),
          Text(
            summary.isTopTier
                ? lang.t('points_top_tier')
                : lang.t('points_next_tier', {
                    'points': summary.pointsToNextTier ?? 0,
                    'tier': lang.t('points_tier_${summary.nextTierId}'),
                  }),
            style: AppTypography.labelMedium.copyWith(
              color: onPrimary.withValues(alpha: .95),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final PointsSummary summary;

  const _StatsRow({required this.summary});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.trending_up_rounded,
            color: AppColors.success,
            label: lang.t('points_lifetime'),
            value: '${summary.lifetimeEarned} ${lang.t('points_unit')}',
          ),
        ),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: _StatCard(
            icon: Icons.hourglass_bottom_rounded,
            color: AppPrimitiveColors.warningDark,
            label: lang.t('points_expiring'),
            value: summary.hasExpiring
                ? lang.t('points_expiring_value', {
                    'points': summary.expiringPoints,
                    'date': _date(summary.expiringAt!),
                  })
                : lang.t('points_expiring_none'),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _StatCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.onSurface.withValues(alpha: .04),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          SizedBox(height: AppSpacing.sm),
          Text(
            label,
            style: AppTypography.labelMedium.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            value,
            style: AppTypography.titleSmall.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final steps = <(IconData, String, String)>[
      (Icons.shopping_bag_outlined, 'points_how_1', 'points_how_1_body'),
      (Icons.savings_outlined, 'points_how_2', 'points_how_2_body'),
      (Icons.redeem_rounded, 'points_how_3', 'points_how_3_body'),
    ];

    return Container(
      padding: EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: scheme.onSurface.withValues(alpha: .04),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionTitle(lang.t('points_how_title')),
          SizedBox(height: AppSpacing.md),
          for (var i = 0; i < steps.length; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: .12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(steps[i].$1, size: 20, color: AppColors.primary),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lang.t(steps[i].$2),
                        style: AppTypography.titleSmall.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: AppSpacing.xxs),
                      Text(
                        lang.t(steps[i].$3),
                        style: AppTypography.bodySmall.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (i != steps.length - 1) SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w800),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Text(
        lang.t('points_history_empty'),
        textAlign: TextAlign.center,
        style: AppTypography.bodyMedium.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          height: 1.6,
        ),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final PointsTransaction tx;

  const _TransactionTile({required this.tx});

  (IconData, String) get _meta {
    switch (tx.type) {
      case PointsTransactionType.earn:
        return (Icons.add_shopping_cart_rounded, 'points_tx_earn');
      case PointsTransactionType.redeem:
        return (Icons.redeem_rounded, 'points_tx_redeem');
      case PointsTransactionType.bonus:
        return (Icons.card_giftcard_rounded, 'points_tx_bonus');
      case PointsTransactionType.expire:
        return (Icons.hourglass_disabled_rounded, 'points_tx_expire');
      case PointsTransactionType.refund:
        return (Icons.undo_rounded, 'points_tx_refund');
      case PointsTransactionType.adjustment:
        return (Icons.tune_rounded, 'points_tx_adjust');
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final meta = _meta;
    final color = tx.isCredit ? AppColors.success : AppColors.error;
    final subtitle = tx.orderNumber != null
        ? '${lang.t('points_order_ref', {'number': tx.orderNumber})} · ${_date(tx.createdAt)}'
        : _date(tx.createdAt);

    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.sm),
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.onSurface.withValues(alpha: .03),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .12),
              shape: BoxShape.circle,
            ),
            child: Icon(meta.$1, size: 20, color: color),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lang.t(meta.$2),
                  style: AppTypography.titleSmall.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: AppSpacing.xxs),
                Text(
                  subtitle,
                  style: AppTypography.labelMedium.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          _LtrText(
            '${tx.isCredit ? '+' : '−'}${tx.points.abs()}',
            style: AppTypography.titleMedium.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
