import 'package:flutter_animated_barcode_scanner/flutter_animated_barcode_scanner.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const corners = [
    Offset(10, 10),
    Offset(90, 10),
    Offset(90, 90),
    Offset(10, 90),
  ];

  testWidgets('BasicBarcodeRectangle paints with the given image size',
      (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: BasicBarcodeRectangle(
            cornerPoints: corners,
            imageSize: Size(100, 100),
            color: Colors.red,
            strokeWidth: 3,
          ),
        ),
      ),
    );

    final paint = tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(BasicBarcodeRectangle),
        matching: find.byType(CustomPaint),
      ),
    );
    expect(paint.size, const Size(100, 100));
    expect(paint.painter, isNotNull);
    expect(tester.takeException(), isNull);
  });
}
