import 'package:camera_platform_interface/camera_platform_interface.dart'
    as platform;
import 'package:flutter/services.dart';
import 'package:flutter_animated_barcode_scanner/flutter_animated_barcode_scanner.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/fake_camera_platform.dart';
import 'helpers/mlkit_mock.dart';
import 'helpers/pump_helpers.dart';

void main() {
  late FakeCameraPlatform fake;
  late MlKitBarcodeMock mlkit;
  late OrientationRecorder orientations;

  setUp(() {
    fake = FakeCameraPlatform();
    platform.CameraPlatform.instance = fake;
    mlkit = MlKitBarcodeMock()..install();
    orientations = OrientationRecorder()..install();
  });

  tearDown(() {
    mlkit.uninstall();
    orientations.uninstall();
  });

  BarcodeScannerPreview preview() => BarcodeScannerPreview(
        originalPreferredOrientations: const [DeviceOrientation.portraitUp],
      );

  Widget wrapper({
    BarcodeScannerPreviewMode? mode,
    bool finder = true,
  }) {
    final p = preview();
    final finderWidget = finder ? const Text('finder') : null;
    return Align(
      alignment: Alignment.topLeft,
      child: mode == null
          ? BarcodeScannerPreviewWrapper(
              barcodeScannerPreview: p,
              finderWidget: finderWidget,
            )
          : BarcodeScannerPreviewWrapper(
              mode: mode,
              barcodeScannerPreview: p,
              finderWidget: finderWidget,
            ),
    );
  }

  test('defaults to the square mode', () {
    final w = BarcodeScannerPreviewWrapper(barcodeScannerPreview: preview());

    expect(w.mode, BarcodeScannerPreviewMode.square);
    expect(w.finderWidget, isNull);
  });

  test('has three layout modes', () {
    expect(BarcodeScannerPreviewMode.values, [
      BarcodeScannerPreviewMode.fullscreen,
      BarcodeScannerPreviewMode.fitToPicture,
      BarcodeScannerPreviewMode.square,
    ]);
  });

  testWidgets('square mode renders a square with the finder', (tester) async {
    await pumpApp(tester, wrapper());
    await settle(tester);

    expect(find.byType(BarcodeScannerPreview), findsOneWidget);
    expect(find.text('finder'), findsOneWidget);
    final size = tester.getSize(find.byType(BarcodeScannerPreviewWrapper));
    expect(size.width, size.height);
  });

  testWidgets('square mode works without a finder', (tester) async {
    await pumpApp(tester, wrapper(finder: false));
    await settle(tester);

    expect(find.byType(BarcodeScannerPreview), findsOneWidget);
    expect(find.text('finder'), findsNothing);
  });

  testWidgets('fitToPicture mode uses the camera preview size',
      (tester) async {
    await pumpApp(
      tester,
      wrapper(mode: BarcodeScannerPreviewMode.fitToPicture),
    );
    await settle(tester);

    expect(
      tester.getSize(find.byType(BarcodeScannerPreviewWrapper)),
      const Size(640, 480),
    );
    expect(find.text('finder'), findsOneWidget);
  });

  testWidgets('fullscreen mode fills the screen and scales the preview',
      (tester) async {
    await pumpApp(
      tester,
      wrapper(mode: BarcodeScannerPreviewMode.fullscreen),
    );
    await settle(tester);

    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    expect(tester.getSize(find.byType(BarcodeScannerPreviewWrapper)), screen);
    expect(
      find.ancestor(
        of: find.byType(BarcodeScannerPreview),
        matching: find.byType(Transform),
      ),
      findsWidgets,
    );
    expect(find.text('finder'), findsOneWidget);
  });

  testWidgets('fullscreen mode works without a finder', (tester) async {
    await pumpApp(
      tester,
      wrapper(mode: BarcodeScannerPreviewMode.fullscreen, finder: false),
    );
    await settle(tester);

    expect(find.byType(BarcodeScannerPreview), findsOneWidget);
    expect(find.text('finder'), findsNothing);
  });
}
