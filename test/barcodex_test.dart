import 'dart:math';
import 'dart:ui';

import 'package:flutter_animated_barcode_scanner/flutter_animated_barcode_scanner.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';

Barcode _barcode({String? raw = 'abc'}) => Barcode(
      type: BarcodeType.text,
      format: BarcodeFormat.qrCode,
      value: null,
      displayValue: raw,
      rawValue: raw,
      rawBytes: null,
      boundingBox: const Rect.fromLTRB(0, 0, 10, 10),
      cornerPoints: const [Point(1, 2), Point(3, 4), Point(5, 6), Point(7, 8)],
    );

void main() {
  test('cornerPoints converts ML Kit points to offsets', () {
    final x = BarcodeX(barcode: _barcode(), imageSize: const Size(100, 200));

    expect(x.cornerPoints, const [
      Offset(1, 2),
      Offset(3, 4),
      Offset(5, 6),
      Offset(7, 8),
    ]);
  });

  test('keeps the barcode and image size it was created with', () {
    final barcode = _barcode();
    final x = BarcodeX(barcode: barcode, imageSize: const Size(100, 200));

    expect(x.barcode, same(barcode));
    expect(x.imageSize, const Size(100, 200));
  });

  test('toString contains the raw value and image size', () {
    final text =
        BarcodeX(barcode: _barcode(), imageSize: const Size(100, 200))
            .toString();

    expect(text, contains('rawValue=abc'));
    expect(text, contains('imageSize=Size(100.0, 200.0)'));
    expect(text, isNot(contains('Closure')));
  });
}
