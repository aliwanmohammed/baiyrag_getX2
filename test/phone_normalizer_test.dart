import 'package:flutter_test/flutter_test.dart';
import 'package:kafo_hypermarket/core/utils/launcher_utils.dart';

void main() {
  test('normalizes Arabic and Persian digits for tel: dialing', () {
    expect(LauncherUtils.normalizePhone(' ٠٧٧ ١٢٣-٤٥٦٧ '), '0771234567');
    expect(LauncherUtils.normalizePhone('+۹۶۷ (۷۷) ۱۲۳ ۴۵۶۷'), '+967771234567');
  });
}
