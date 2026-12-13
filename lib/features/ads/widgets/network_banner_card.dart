import 'package:kafo_hypermarket/core/design_system/tokens/app_visual_tokens.dart';
import 'package:flutter/material.dart';

import '../../../app/widgets/app_cached_image.dart';
import '../models/ad_model.dart';

class NetworkBannerCard extends StatelessWidget {
  final AdModel ad;
  final VoidCallback? onTap;

  const NetworkBannerCard({
    super.key,
    required this.ad,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppMaterialColors.transparent,
      child: InkWell(
        onTap: onTap,
        child: AppCachedImage(
          imageUrl: ad.image,
          fit: BoxFit.cover,
          radius: 0,
        ),
      ),
    );
  }
}
