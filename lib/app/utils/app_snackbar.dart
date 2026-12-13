import 'package:flutter/material.dart';
import '../../core/widgets/app_message.dart';

/// Compatibility facade: all messages share the same visual presenter.
class AppSnackBar {
  AppSnackBar._();
  static void success(BuildContext context, String message) => AppMessage.success(context, message);
}
