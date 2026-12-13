import 'package:kafo_hypermarket/core/design_system/tokens/app_visual_tokens.dart';
import 'package:kafo_hypermarket/core/widgets/app_message.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kafo_hypermarket/app/router/app_routes.dart';

import 'package:kafo_hypermarket/app/localization/lang.dart';
import 'package:kafo_hypermarket/core/design_system/components/app_icon.dart';
import 'package:kafo_hypermarket/core/design_system/components/feedback/app_empty_state.dart';
import 'package:kafo_hypermarket/core/design_system/patterns/app_responsive.dart';
import 'package:kafo_hypermarket/core/design_system/tokens/app_spacing.dart';
import 'package:kafo_hypermarket/core/design_system/tokens/app_typography.dart';
import 'package:kafo_hypermarket/core/widgets/app_page_header.dart';

import '../controllers/notification_controller.dart';
import '../models/notification_model.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final NotificationController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<NotificationController>();
    controller.load();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppPageHeader(
        title: lang.t('notifications'),
        actions: [
          GetBuilder<NotificationController>(
            builder: (controller) {
              if (controller.unreadCount == 0) {
                return const SizedBox.shrink();
              }

              return IconButton(
                tooltip: lang.t('mark_all_read'),
                onPressed:
                    controller.actionInProgress ? null : _handleMarkAllAsRead,
                icon: const Icon(Icons.done_all_rounded),
              );
            },
          ),
        ],
      ),
      body: AppConstrainedContent(
        child: GetBuilder<NotificationController>(
          builder: (controller) {
            if (controller.loading && controller.notifications.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (controller.error != null && controller.notifications.isEmpty) {
              return _ErrorView(
                message: controller.error!,
                onRetry: () => controller.load(showLoading: true),
              );
            }

            if (controller.notifications.isEmpty) {
              return RefreshIndicator(
                onRefresh: () => controller.load(showLoading: false),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(height: MediaQuery.sizeOf(context).height * 0.22),
                    AppEmptyState(
                      icon: Icons.notifications_off_outlined,
                      title: lang.t('no_notifications'),
                      subtitle: lang.t('no_notifications_current'),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () => controller.load(showLoading: false),
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(AppSpacing.md),
                itemCount: controller.notifications.length,
                separatorBuilder: (_, __) => SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final notification = controller.notifications[index];
                  return _NotificationTile(
                    notification: notification,
                    onTap: () => _handleMarkAsRead(notification),
                    onDelete: () => _handleDelete(notification),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _handleMarkAllAsRead() async {
    final success = await controller.markAllAsRead();
    if (!mounted || success) return;
    AppMessage.error(context, lang.t('notifications_action_error'));
  }

  Future<void> _handleMarkAsRead(NotificationModel notification) async {
    if (!notification.isRead) {
      final success = await controller.markAsRead(notification);
      if (!mounted) return;
      if (!success) {
        AppMessage.error(context, lang.t('notifications_action_error'));
        return;
      }
    }

    if (!mounted) return;
    _openNotificationReference(notification);
  }

  void _openNotificationReference(NotificationModel notification) {
    final referenceType = notification.referenceType?.toLowerCase();
    final type = notification.type.toLowerCase();

    if (referenceType == 'order' || type.startsWith('order_')) {
      context.push(AppRoutes.orders);
      return;
    }

    if (referenceType == 'offer' ||
        referenceType == 'promotion' ||
        type == 'offer_created' ||
        type == 'offer_expired' ||
        type == 'promotion') {
      context.push(AppRoutes.ads);
    }
  }

  Future<bool> _handleDelete(NotificationModel notification) async {
    final success = await controller.delete(notification);
    if (!mounted || success) return success;
    AppMessage.error(context, lang.t('notifications_action_error'));
    return false;
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.onTap,
    required this.onDelete,
  });

  final NotificationModel notification;
  final VoidCallback onTap;
  final Future<bool> Function() onDelete;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Dismissible(
      key: ValueKey('notification-${notification.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => onDelete(),
      background: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Container(
          width: 72,
          margin: const EdgeInsets.symmetric(vertical: 1),
          decoration: BoxDecoration(
            color: colorScheme.errorContainer,
            borderRadius: BorderRadius.circular(AppVisualRadii.n12),
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.delete_outline_rounded,
            color: colorScheme.onErrorContainer,
          ),
        ),
      ),
      child: Card(
        clipBehavior: Clip.antiAlias,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppVisualRadii.n12),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        color: colorScheme.surface,
        child: Material(
          color: notification.isRead
              ? AppMaterialColors.transparent
              : colorScheme.primary.withValues(alpha: 0.06),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _NotificationIcon(
                    type: notification.type,
                    isRead: notification.isRead,
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                notification.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.titleMedium.copyWith(
                                  fontWeight: notification.isRead
                                      ? FontWeight.w600
                                      : FontWeight.w800,
                                ),
                              ),
                            ),
                            if (!notification.isRead) ...[
                              SizedBox(width: AppSpacing.xs),
                              Container(
                                width: 9,
                                height: 9,
                                margin: const EdgeInsets.only(top: 5),
                                decoration: BoxDecoration(
                                  color: colorScheme.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ],
                        ),
                        SizedBox(height: AppSpacing.xs),
                        Text(
                          notification.message,
                          style: AppTypography.bodyMedium.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        SizedBox(height: AppSpacing.xs),
                        Text(
                          _formatDate(notification.createdAt),
                          style: AppTypography.labelSmall.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';

    final difference = DateTime.now().difference(date);
    if (difference.inMinutes < 1) return lang.t('just_now');
    if (difference.inMinutes < 60) {
      return lang.t('minutes_ago', {'count': difference.inMinutes});
    }
    if (difference.inHours < 24) {
      return lang.t('hours_ago', {'count': difference.inHours});
    }
    if (difference.inDays < 7) {
      return lang.t('days_ago', {'count': difference.inDays});
    }

    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    return '$day/$month/${local.year}';
  }
}

class _NotificationIcon extends StatelessWidget {
  const _NotificationIcon({
    required this.type,
    required this.isRead,
  });

  final String type;
  final bool isRead;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    IconData icon;
    switch (type) {
      case 'order_created':
      case 'order_confirmed':
      case 'order_processing':
        icon = Icons.receipt_long_outlined;
        break;
      case 'order_shipped':
      case 'delivery_assigned':
        icon = Icons.local_shipping_outlined;
        break;
      case 'order_delivered':
        icon = Icons.check_circle_outline_rounded;
        break;
      case 'order_cancelled':
        icon = Icons.cancel_outlined;
        break;
      case 'offer_created':
      case 'offer_expired':
      case 'promotion':
        icon = Icons.local_offer_outlined;
        break;
      default:
        icon = Icons.notifications_outlined;
    }

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: isRead
            ? colorScheme.surfaceContainerHighest
            : colorScheme.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppVisualRadii.n12),
      ),
      alignment: Alignment.center,
      child: AppIcon(
        icon,
        color: isRead ? colorScheme.onSurfaceVariant : colorScheme.primary,
        size: AppIconSize.medium,
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: colorScheme.error,
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium,
            ),
            SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(lang.t('retry')),
            ),
          ],
        ),
      ),
    );
  }
}
