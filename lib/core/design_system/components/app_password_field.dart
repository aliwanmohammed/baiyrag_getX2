import 'package:flutter/material.dart';

import 'app_icon.dart';
import 'app_text_field.dart';

/// Shared password field used by authentication forms.
///
/// Keeps password visibility UI consistent without changing validation or
/// authentication behavior owned by the feature controllers.
class AppPasswordField extends StatelessWidget {
  final String hint;
  final TextEditingController controller;
  final bool obscureText;
  final VoidCallback onToggleVisibility;
  final IconData prefixIcon;
  final String showTooltip;
  final String hideTooltip;

  const AppPasswordField({
    super.key,
    required this.hint,
    required this.controller,
    required this.obscureText,
    required this.onToggleVisibility,
    required this.showTooltip,
    required this.hideTooltip,
    this.prefixIcon = Icons.lock_outline,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AppTextField(
      hint: hint,
      controller: controller,
      obscureText: obscureText,
      prefixIcon: AppIcon(prefixIcon),
      suffixIcon: IconButton(
        constraints: const BoxConstraints(
          minWidth: 48,
          minHeight: 48,
        ),
        tooltip: obscureText ? showTooltip : hideTooltip,
        icon: AppIcon(
          obscureText
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
          color: colorScheme.onSurfaceVariant,
        ),
        onPressed: onToggleVisibility,
      ),
    );
  }
}
