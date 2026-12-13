import 'package:kafo_hypermarket/core/design_system/tokens/app_layout.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kafo_hypermarket/app/router/app_routes.dart';
import 'package:get/get.dart';
import 'package:kafo_hypermarket/features/auth/controllers/auth_controller.dart';
import 'package:kafo_hypermarket/app/localization/lang.dart';
import 'package:kafo_hypermarket/core/design_system/components/app_call_button.dart';
import 'package:kafo_hypermarket/core/design_system/tokens/app_spacing.dart';
import 'package:kafo_hypermarket/core/design_system/tokens/app_typography.dart';

/// Read-only admin identity; uses the authenticated session, not demo data.
class AdminProfileScreen extends StatelessWidget {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Get.find<AuthController>().user;
    final phone = user?.phone;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(lang.t('profile'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppLayout.floatingNavClearance),
        children: [
          Center(
              child: CircleAvatar(
                  radius: 42,
                  backgroundColor: scheme.primaryContainer,
                  child: Icon(Icons.admin_panel_settings_outlined,
                      size: 42, color: scheme.onPrimaryContainer))),
          const SizedBox(height: 20),
          ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(user?.name ?? '—')),
          ListTile(
              leading: const Icon(Icons.email_outlined),
              title: Text(user?.email ?? '—')),
          if (phone != null && phone.isNotEmpty)
            ListTile(
                leading: const Icon(Icons.phone_outlined),
                title: Text(phone, style: AppTypography.bodyMedium),
                trailing: AppCallButton(phone: phone)),
          const SizedBox(height: AppSpacing.xl),
          OutlinedButton.icon(
            onPressed: () async {
              await Get.find<AuthController>().logout();
              if (context.mounted) context.go(AppRoutes.login);
            },
            icon: const Icon(Icons.logout_rounded),
            label: Text(lang.t('logout')),
          ),
        ],
      ),
    );
  }
}
