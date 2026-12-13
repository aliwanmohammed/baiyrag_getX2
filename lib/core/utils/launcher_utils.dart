import 'package:url_launcher/url_launcher.dart';

class LauncherUtils {
  LauncherUtils._();

  static String normalizePhone(String raw) {
    var phone = raw.trim();
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    for (var i = 0; i < 10; i++) {
      phone = phone.replaceAll(arabic[i], '$i').replaceAll(persian[i], '$i');
    }
    return phone.replaceAll(RegExp(r'[\s\-()]'), '');
  }

  static Future<bool> callPhone(String phone) async {
    final normalized = normalizePhone(phone);
    if (normalized.isEmpty || !RegExp(r'^\+?[0-9*#]+$').hasMatch(normalized)) return false;
    final uri = Uri(scheme: 'tel', path: normalized);
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        return true;
      }
    } catch (_) {
      // Try the default platform handler below.
    }
    try {
      return await launchUrl(uri, mode: LaunchMode.platformDefault);
    } catch (_) {
      return false;
    }
  }

  static Future<bool> openMap(double latitude, double longitude) async {
    try {
      final geoUri = Uri.parse('geo:$latitude,$longitude');
      if (await canLaunchUrl(geoUri)) return await launchUrl(geoUri);
    } catch (_) {}
    return openMapQuery('$latitude,$longitude');
  }

  static Future<bool> openMapQuery(String query) async {
    final value = query.trim();
    if (value.isEmpty) return false;
    final uri = Uri.https(
      'www.google.com',
      '/maps/search/',
      {'api': '1', 'query': value},
    );
    try {
      if (await canLaunchUrl(uri)) {
        return await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}
    return false;
  }
}
