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

  testWidgets('exposes the default customization values', (tester) async {
    const finder = AnimatedBarcodeFinder();

    expect(finder.apertureEdge, 48.0);
    expect(finder.viewFinderEdge, 32.0);
    expect(finder.borderColor, Colors.white);
    expect(finder.borderStrokeWidth, 2);
    expect(finder.borderAnimationDuration, const Duration(milliseconds: 300));
    expect(finder.borderAnimationDelta, 5);
    expect(finder.hasLine, isTrue);
    expect(finder.lineColor, Colors.white);
    expect(finder.lineStrokeWidth, 2);
    expect(finder.lineAnimationDuration, const Duration(milliseconds: 1000));
    expect(finder.lineMargin, const EdgeInsets.all(2));
  });

  testWidgets('static constructor disables every animation', (tester) async {
    const finder = AnimatedBarcodeFinder.static();

    expect(finder.lineAnimationDuration, Duration.zero);
    expect(finder.borderAnimationDuration, Duration.zero);
    expect(finder.lineAnimationCurve, Curves.linear);
    expect(finder.borderAnimationCurve, Curves.linear);
  });

  testWidgets('uses the custom line color', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const AnimatedBarcodeFinder.static(
          lineColor: Colors.red,
          lineStrokeWidth: 4,
        ),
      ),
    );
    await tester.pump();

    final line = find.byWidgetPredicate(
      (w) => w is Container && w.color == Colors.red,
    );
    expect(line, findsOneWidget);
  });

  testWidgets('the scanning line sweeps while animated', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const AnimatedBarcodeFinder(
          lineColor: Colors.red,
          lineAnimationDuration: Duration(seconds: 1),
        ),
      ),
    );
    final line = find.byWidgetPredicate(
      (w) => w is Container && w.color == Colors.red,
    );
    final start = tester.getCenter(line).dy;

    await tester.pump(const Duration(milliseconds: 250));
    final later = tester.getCenter(line).dy;

    expect(later, isNot(start));
  });

  testWidgets('the static scanning line stays in the middle', (tester) async {
    await tester.pumpWidget(
      _wrap(const AnimatedBarcodeFinder.static(lineColor: Colors.red)),
    );
    final line = find.byWidgetPredicate(
      (w) => w is Container && w.color == Colors.red,
    );
    final before = tester.getCenter(line);

    await tester.pump(const Duration(seconds: 1));

    expect(tester.getCenter(line), before);
  });

  testWidgets('the cut-out follows the aperture edge', (tester) async {
    await tester.pumpWidget(
      _wrap(const AnimatedBarcodeFinder.static(apertureEdge: 100)),
    );
    await tester.pump();

    final side = tester.view.physicalSize.shortestSide /
            tester.view.devicePixelRatio -
        200;
    final mask = find.byWidgetPredicate(
      (w) => w is Container && w.color == Colors.white,
    );
    expect(tester.getSize(mask.first), Size(side, side));
  });

  testWidgets('keeps animating without errors and disposes cleanly',
      (tester) async {
    await tester.pumpWidget(_wrap(const AnimatedBarcodeFinder()));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpWidget(const SizedBox());

    expect(tester.takeException(), isNull);
  });
}
