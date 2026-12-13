import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../utils/launcher_utils.dart';

/// Shared user actions used by contact/content and delivery surfaces.
/// Kept outside individual screens so copy/call/map behavior has one source of truth.
class AppActionsController extends GetxController {
  Future<bool> copyText(String value) async {
    final text = value.trim();
    if (text.isEmpty) return false;
    await Clipboard.setData(ClipboardData(text: text));
    return true;
  }

  Future<bool> callPhone(String phone) => LauncherUtils.callPhone(phone);

  Future<bool> openMap({double? latitude, double? longitude, String? address}) {
    if (latitude != null && longitude != null) {
      return LauncherUtils.openMap(latitude, longitude);
    }
    return LauncherUtils.openMapQuery(address ?? '');
  }
}
