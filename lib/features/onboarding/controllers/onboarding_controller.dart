import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/router/app_routes.dart';

class OnboardingController extends GetxController {
  static const onboardingCompletedKey = 'onboarding_completed';
  static const int pageCount = 4;

  int _currentPage = 0;
  bool _completing = false;

  int get currentPage => _currentPage;
  bool get isLastPage => _currentPage >= pageCount - 1;
  bool get isCompleting => _completing;

  void setPage(int page) {
    if (page < 0 || page >= pageCount || page == _currentPage) return;
    _currentPage = page;
    update();
  }

  Future<String> complete({String targetRoute = AppRoutes.home}) async {
    if (_completing) return targetRoute;
    _completing = true;
    update();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(onboardingCompletedKey, true);
      return targetRoute;
    } finally {
      _completing = false;
      update();
    }
  }
}
