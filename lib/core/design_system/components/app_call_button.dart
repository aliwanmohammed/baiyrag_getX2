import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/localization/lang.dart';
import '../../controllers/app_actions_controller.dart';
import '../../widgets/app_message.dart';
import '../tokens/app_colors.dart';
import 'app_icon.dart';

/// Single phone action for all roles. A tel: link opens the system dialer;
/// the application never requests CALL_PHONE or places calls itself.
class AppCallButton extends StatelessWidget {
  const AppCallButton({
    super.key,
    required this.phone,
    this.color,
    this.tooltip,
  });

  final String phone;
  final Color? color;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip ?? lang.t('call'),
      onPressed: phone.trim().isEmpty ? null : () async {
        final ok = await Get.find<AppActionsController>().callPhone(phone);
        if (!ok && context.mounted) {
          AppMessage.error(context, lang.t('call_unavailable'));
        }
      },
      icon: AppIcon(
        Icons.phone_outlined,
        size: AppIconSize.small,
        color: color ?? AppColors.success,
      ),
    );
  }
}
