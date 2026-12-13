import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/app_actions_controller.dart';
import '../../widgets/app_message.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_typography.dart';
import 'app_icon.dart';
import 'app_call_button.dart';

class AppContactActionTile extends StatelessWidget {
  final String title;
  final String value;
  final String copyLabel;
  final String copySuccessMessage;
  final String callLabel;
  final String callErrorMessage;
  final String mapLabel;
  final String mapErrorMessage;
  final bool canCall;
  final bool canMap;
  final double? latitude;
  final double? longitude;
  final IconData icon;

  const AppContactActionTile({
    super.key,
    required this.title,
    required this.value,
    required this.copyLabel,
    required this.copySuccessMessage,
    required this.callLabel,
    required this.callErrorMessage,
    required this.mapLabel,
    required this.mapErrorMessage,
    this.canCall = false,
    this.canMap = false,
    this.latitude,
    this.longitude,
    this.icon = Icons.contact_support_outlined,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final actions = Get.find<AppActionsController>();

    Future<void> copy(BuildContext context) async {
      final ok = await actions.copyText(value);
      if (context.mounted && ok) AppMessage.success(context, copySuccessMessage);
    }

    Future<void> map(BuildContext context) async {
      final ok = await actions.openMap(
        latitude: latitude,
        longitude: longitude,
        address: value,
      );
      if (context.mounted && !ok) AppMessage.error(context, mapErrorMessage);
    }

    Widget actionsRow() => Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 0,
          children: [
            if (value.trim().isNotEmpty)
              IconButton(
                tooltip: copyLabel,
                onPressed: () => copy(context),
                icon: const AppIcon(Icons.copy_outlined, size: AppIconSize.small),
              ),
            if (canCall)
              AppCallButton(phone: value, tooltip: callLabel),
            if (canMap)
              IconButton(
                tooltip: mapLabel,
                onPressed: () => map(context),
                icon: const AppIcon(Icons.map_outlined, size: AppIconSize.small, color: AppColors.primary),
              ),
          ],
        );

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 360;
        final info = Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: .10),
                borderRadius: BorderRadius.circular(14),
              ),
              child: AppIcon(icon, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.labelMedium.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(value, maxLines: compact ? 4 : 3, overflow: TextOverflow.ellipsis, style: AppTypography.bodyMedium),
                ],
              ),
            ),
          ],
        );

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: scheme.outlineVariant.withValues(alpha: .55)),
            boxShadow: const [
              BoxShadow(color: Color(0x0A000000), blurRadius: 14, offset: Offset(0, 4)),
            ],
          ),
          child: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    info,
                    const SizedBox(height: 4),
                    actionsRow(),
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: info),
                    const SizedBox(width: 4),
                    actionsRow(),
                  ],
                ),
        );
      },
    );
  }
}
