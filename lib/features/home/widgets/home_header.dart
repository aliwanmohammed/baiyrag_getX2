import 'package:kafo_hypermarket/core/design_system/tokens/app_visual_tokens.dart';
import 'package:kafo_hypermarket/app/localization/lang.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:get/get.dart';

import '../../../app/router/app_routes.dart';
import 'package:kafo_hypermarket/core/design_system/tokens/app_typography.dart';
import '../../../core/design_system/components/app_icon.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../notifications/controllers/notification_controller.dart';

class HomeHeader extends StatelessWidget {
  final bool isOverlay;

  const HomeHeader({super.key, this.isOverlay = true});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AuthController>(builder: (_) => _buildGetX0(context));
  }

  Widget _buildGetX0(BuildContext context) {
    final user = Get.find<AuthController>().user;
    final textColor = isOverlay
        ? AppMaterialColors.white
        : Theme.of(context).colorScheme.onSurface;
    final hintColor = isOverlay
        ? AppMaterialColors.white.withValues(alpha: 0.90)
        : Theme.of(context).colorScheme.onSurfaceVariant;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      lang.t('hello'),
                      style: AppTypography.labelMedium.copyWith(
                        color: hintColor,
                        fontWeight: FontWeight.w600,
                        fontSize: AppVisualFontSizes.n13,
                        height: 1.2,
                        shadows: isOverlay
                            ? [
                                Shadow(
                                  color: AppMaterialColors.black
                                      .withValues(alpha: 0.45),
                                  blurRadius: 6,
                                  offset: Offset(0, 1),
                                ),
                              ]
                            : null,
                      ),
                    ),
                    SizedBox(width: 4),
                    Text(
                      '👋',
                      style: TextStyle(
                        fontSize: AppVisualFontSizes.n13,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 1),
                Text(
                  user?.name.isNotEmpty == true ? user!.name : lang.t('guest'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.headlineMedium.copyWith(
                    fontWeight: FontWeight.w900,
                    fontSize: AppVisualFontSizes.n24,
                    color: textColor,
                    height: 1.15,
                    shadows: isOverlay
                        ? [
                            Shadow(
                              color: AppMaterialColors.black
                                  .withValues(alpha: 0.50),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                ),
              ],
            ),
          ),
          if (user == null)
            _HeaderIconButton(
              icon: Icons.notifications_none_rounded,
              hasBadge: false,
              onTap: () => context.push(AppRoutes.notifications),
            )
          else
            GetBuilder<NotificationController>(
              initState: (_) {
                // Silent refresh so the dot reflects the real unread count.
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  Get.find<NotificationController>().load(showLoading: false);
                });
              },
              builder: (notifications) => _HeaderIconButton(
                icon: Icons.notifications_none_rounded,
                hasBadge: notifications.unreadCount > 0,
                onTap: () => context.push(AppRoutes.notifications),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final bool hasBadge;
  final VoidCallback onTap;

  const _HeaderIconButton({
    required this.icon,
    required this.hasBadge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppMaterialColors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppVisualRadii.n14),
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppMaterialColors.white,
            borderRadius: BorderRadius.circular(AppVisualRadii.n14),
            boxShadow: [
              BoxShadow(
                color: AppMaterialColors.black.withValues(alpha: 0.08),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              AppIcon(
                Icons.notifications_none_rounded,
                size: AppIconSize.small,
                color: AppVisualColors.cFF1E1E1E,
              ),
              if (hasBadge)
                Positioned(
                  top: 9,
                  right: 9,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppVisualColors.cFFFF3B30,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
