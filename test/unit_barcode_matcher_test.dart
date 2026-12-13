import 'package:flutter_test/flutter_test.dart';
import 'package:kafo_hypermarket/features/scanner/controllers/unit_barcode_matcher.dart';

void main() {
  test('exact unit barcode lookup preserves leading zeros', () {
    expect(UnitBarcodeMatcher.findIndex(['001234', '987654'], ' 001234 '), 0);
    expect(UnitBarcodeMatcher.findIndex(['001234', '987654'], '987654'), 1);
    expect(UnitBarcodeMatcher.findIndex(['001234'], '1234'), -1);
  });

  test('does not fall back to a product/item number', () {
    const itemCode = '555';
    expect(UnitBarcodeMatcher.findIndex(['0123456789012'], itemCode), -1);
    expect(UnitBarcodeMatcher.findIndex([], ''), -1);
  });
}
