import 'dart:async';
import 'package:flutter/material.dart';

import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_radius.dart';
import '../design_system/tokens/app_motion.dart';
import '../design_system/tokens/app_typography.dart';
import '../../app/router/app_navigator.dart';

enum AppMessageType { success, error, warning, info }

/// A single reusable, keyboard-aware notification over any route or modal.
/// Text flows naturally (no fixed height) and never inherits underline styling.
class AppMessage {
  AppMessage._();

  static OverlayEntry? _entry;
  static Timer? _timer;

  static void success(BuildContext context, String message, {
    String? title, String? actionLabel, VoidCallback? onAction,
    Duration duration = const Duration(seconds: 3),
  }) => _show(context, message, title: title, type: AppMessageType.success,
      actionLabel: actionLabel, onAction: onAction, duration: duration);

  static void error(BuildContext context, String message, {
    String? title, String? actionLabel, VoidCallback? onAction,
    Duration duration = const Duration(seconds: 4),
  }) => _show(context, message, title: title, type: AppMessageType.error,
      actionLabel: actionLabel, onAction: onAction, duration: duration);

  static void warning(BuildContext context, String message, {
    String? title, String? actionLabel, VoidCallback? onAction,
    Duration duration = const Duration(seconds: 3),
  }) => _show(context, message, title: title, type: AppMessageType.warning,
      actionLabel: actionLabel, onAction: onAction, duration: duration);

  static void info(BuildContext context, String message, {
    String? title, String? actionLabel, VoidCallback? onAction,
    Duration duration = const Duration(seconds: 3),
  }) => _show(context, message, title: title, type: AppMessageType.info,
      actionLabel: actionLabel, onAction: onAction, duration: duration);

  static void _show(BuildContext context, String message, {
    required AppMessageType type, String? title,
    String? actionLabel, VoidCallback? onAction,
    required Duration duration,
  }) {
    if (!context.mounted) return;
    final overlay = rootNavigatorKey.currentState?.overlay;
    if (overlay == null) return;
    _dismiss();
    _entry = OverlayEntry(
      builder: (overlayContext) {
        final insets = MediaQuery.viewInsetsOf(overlayContext);
        return Positioned(
          left: 16, right: 16,
          bottom: insets.bottom + 14,
          child: SafeArea(
            top: false,
            child: Align(
              heightFactor: 1,
              widthFactor: 1,
              alignment: Alignment.bottomCenter,
              child: _MessageToast(
                message: message,
                title: title,
                type: type,
                actionLabel: actionLabel,
                onDismiss: _dismiss,
                onAction: () { _dismiss(); onAction?.call(); },
              ),
            ),
          ),
        );
      },
    );
    overlay.insert(_entry!);
    _timer = Timer(duration, _dismiss);
  }

  static void _dismiss() {
    _timer?.cancel();
    _timer = null;
    _entry?.remove();
    _entry = null;
  }
}

class _MessageToast extends StatefulWidget {
  const _MessageToast({required this.message, this.title, required this.type,
      this.actionLabel, required this.onDismiss, required this.onAction});
  final String message;
  final String? title;
  final AppMessageType type;
  final String? actionLabel;
  final VoidCallback onDismiss;
  final VoidCallback onAction;

  @override
  State<_MessageToast> createState() => _MessageToastState();
}

class _MessageToastState extends State<_MessageToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation;
  @override
  void initState() {
    super.initState();
    _animation = AnimationController(vsync: this, duration: AppMotion.normal)
      ..forward();
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  Color get _accent => switch (widget.type) {
    AppMessageType.success => AppColors.success,
    AppMessageType.error => AppColors.error,
    AppMessageType.warning => AppColors.warning,
    AppMessageType.info => AppColors.info,
  };

  IconData get _symbol => switch (widget.type) {
    AppMessageType.success => Icons.check_circle_rounded,
    AppMessageType.error => Icons.error_rounded,
    AppMessageType.warning => Icons.warning_rounded,
    AppMessageType.info => Icons.info_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final title = widget.title?.trim();
    return FadeTransition(
      opacity: CurvedAnimation(parent: _animation, curve: Curves.easeOut),
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, .18), end: Offset.zero)
            .animate(CurvedAnimation(parent: _animation, curve: Curves.easeOutCubic)),
        child: Material(
          color: scheme.surface,
          elevation: 10,
          shadowColor: scheme.shadow.withValues(alpha: .18),
          borderRadius: AppRadius.lgRadius,
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60, maxWidth: 560),
            child: IntrinsicHeight(
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 4, color: _accent),
                const SizedBox(width: 12),
                Icon(_symbol, color: _accent, size: 27),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (title != null && title.isNotEmpty) ...[
                          Text(title, maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: AppTypography.labelLarge.copyWith(color: scheme.onSurface,
                              fontWeight: FontWeight.w800, decoration: TextDecoration.none)),
                          const SizedBox(height: 3),
                        ],
                        Text(widget.message, maxLines: 5, softWrap: true,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodyMedium.copyWith(color: scheme.onSurface,
                            height: 1.55, decoration: TextDecoration.none)),
                        if (widget.actionLabel != null) ...[
                          const SizedBox(height: 4),
                          TextButton(
                            onPressed: widget.onAction,
                            child: Text(widget.actionLabel!, style: AppTypography.labelMedium.copyWith(
                              color: _accent, decoration: TextDecoration.none)),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'إغلاق',
                  onPressed: widget.onDismiss,
                  icon: Icon(Icons.close_rounded, size: 19, color: scheme.onSurfaceVariant),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
