import 'dart:async';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/router/app_routes.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../auth/models/user_model.dart';

class SplashController extends GetxController {
  bool _started = false;

  Future<String?> resolveRoute() async {
    if (_started) return null;
    _started = true;

    final prefs = await SharedPreferences.getInstance();
    final completed = prefs.getBool('onboarding_completed') ?? false;
    final auth = Get.find<AuthController>();

    if (!auth.sessionInitialized) {
      final completer = Completer<void>();
      void listener() {
        if (auth.sessionInitialized && !completer.isCompleted) {
          completer.complete();
        }
      }
      auth.addListener(listener);
      try {
        await completer.future;
      } finally {
        auth.removeListener(listener);
      }
    }

    await Future<void>.delayed(const Duration(milliseconds: 500));

    if (!completed) return AppRoutes.onboarding;
    if (!auth.isLoggedIn) return AppRoutes.home;

    switch (auth.user!.role) {
      case UserRole.admin:
        return AppRoutes.adminReports;
      case UserRole.delivery:
        return AppRoutes.deliveryHome;
      case UserRole.customer:
        return auth.consumePendingRedirect();
    }
  }
}
