import 'package:kafo_hypermarket/app/localization/lang.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design_system/components/feedback/app_empty_state.dart';
import '../../../core/design_system/components/feedback/app_error_state.dart';
import '../../../core/design_system/components/feedback/app_loading.dart';
import '../../../core/design_system/tokens/app_radius.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/widgets/app_page_header.dart';
import '../controllers/ads_controller.dart';
import '../models/ad_model.dart';
import '../widgets/network_banner_card.dart';
import '../../../app/router/app_routes.dart';

class AdsScreen extends StatefulWidget {
  const AdsScreen({super.key});

  @override
  State<AdsScreen> createState() => _AdsScreenState();
}

class _AdsScreenState extends State<AdsScreen> {
  AdsController get controller => Get.find<AdsController>();

  @override
  void initState() {
    super.initState();
    if (controller.ads.isEmpty && !controller.loading) {
      controller.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppPageHeader(title: lang.t('ads')),
      body: GetBuilder<AdsController>(
        builder: (controller) {
          if (controller.loading && controller.ads.isEmpty) {
            return const Center(child: AppLoading());
          }

          if (controller.error != null && controller.ads.isEmpty) {
            return AppErrorState(
              title: lang.t('ads_load_error'),
              message: controller.error!,
              onRetry: controller.load,
            );
          }

          if (controller.ads.isEmpty) {
            return AppEmptyState(
              icon: Icons.campaign_rounded,
              title: lang.t('no_ads'),
            );
          }

          return RefreshIndicator(
            onRefresh: controller.reload,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.xxl,
              ),
              itemCount: controller.ads.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppSpacing.lg),
              itemBuilder: (context, index) {
                final ad = controller.ads[index];
                return _AdListItem(
                  ad: ad,
                  onTap: () => context.push(
                    AppRoutes.adDetails,
                    extra: ad,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _AdListItem extends StatelessWidget {
  final AdModel ad;
  final VoidCallback onTap;

  const _AdListItem({
    required this.ad,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 190,
              child: NetworkBannerCard(ad: ad),
            ),
            if (ad.title.isNotEmpty || ad.description.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (ad.title.isNotEmpty)
                      Text(
                        ad.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleMedium,
                      ),
                    if (ad.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        ad.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySmall.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
