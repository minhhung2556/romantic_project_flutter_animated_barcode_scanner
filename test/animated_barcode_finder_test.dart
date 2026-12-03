import 'package:flutter_animated_barcode_scanner/flutter_animated_barcode_scanner.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('AnimatedBarcodeFinder renders and shows its child',
      (tester) async {
    await tester.pumpWidget(
      _wrap(const AnimatedBarcodeFinder(child: Text('overlay'))),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(AnimatedBarcodeFinder), findsOneWidget);
    expect(find.text('overlay'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AnimatedBarcodeFinder.static renders without animation',
      (tester) async {
    await tester.pumpWidget(
      _wrap(const AnimatedBarcodeFinder.static(child: Text('static'))),
    );
    await tester.pump();

    expect(find.text('static'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('hasLine false removes the scanning line', (tester) async {
    await tester.pumpWidget(_wrap(const AnimatedBarcodeFinder.static()));
    final withLine = tester.widgetList(find.byType(Padding)).length;

    await tester.pumpWidget(
      _wrap(const AnimatedBarcodeFinder.static(hasLine: false)),
    );
    final withoutLine = tester.widgetList(find.byType(Padding)).length;

    expect(withoutLine, lessThan(withLine));
  });
}
