/// Match a physical item's printed barcode to an exact product unit barcode.
/// Product IDs, product unique numbers and description search never qualify.
class UnitBarcodeMatcher {
  UnitBarcodeMatcher._();

  static int findIndex(Iterable<String> unitBarcodes, String rawBarcode) {
    final barcode = rawBarcode.trim();
    if (barcode.isEmpty) return -1;
    var index = 0;
    for (final unitBarcode in unitBarcodes) {
      if (unitBarcode.trim() == barcode) return index;
      index++;
    }
    return -1;
  }
}
