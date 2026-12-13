import 'package:kafo_hypermarket/core/design_system/tokens/app_visual_tokens.dart';
import 'package:kafo_hypermarket/app/localization/lang.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/design_system/components/app_button.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../app/widgets/app_cached_image.dart';
import '../models/ad_model.dart';

class AdDetailsScreen extends StatelessWidget {
  final AdModel ad;

  const AdDetailsScreen({super.key, required this.ad});

  Future<void> _openUrl(BuildContext context) async {
    if (ad.url.isEmpty) return;

    final uri = Uri.tryParse(ad.url);
    if (uri == null || !await canLaunchUrl(uri)) return;

    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppPageHeader(title: lang.t('ad_details')),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(AppVisualRadii.n28),
            ),
            child: AppCachedImage(
              imageUrl: ad.image,
              fit: BoxFit.contain,
              radius: 0,
            ),
          ),
          if (ad.title.isNotEmpty || ad.description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (ad.title.isNotEmpty)
                    Text(ad.title, style: AppTypography.headlineSmall),
                  if (ad.description.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      ad.description,
                      style: AppTypography.bodyLarge.copyWith(height: 1.7),
                    ),
                  ],
                  if (ad.url.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      text: lang.t('open_ad'),
                      icon: const Icon(Icons.open_in_new_rounded),
                      onPressed: () => _openUrl(context),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
