import 'package:camera/camera.dart';
import 'package:camera_platform_interface/camera_platform_interface.dart'
    as platform;
import 'package:flutter/services.dart';
import 'package:flutter_animated_barcode_scanner/flutter_animated_barcode_scanner.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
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

  BarcodeScannerPreview preview({
    OnCameraIsReady? onReady,
    OnCameraIsStreaming? onStreaming,
    OnBarcodesFound? onFound,
    OnFailedToProcessBarcode? onFailed,
    BarcodesWidgetBuilder? builder,
    List<BarcodeFormat>? formats,
    Duration switching = Duration.zero,
    ImageFormatGroup? format,
  }) =>
      BarcodeScannerPreview(
        originalPreferredOrientations: const [DeviceOrientation.portraitUp],
        onCameraIsReady: onReady,
        onCameraIsStreaming: onStreaming,
        onBarcodesFound: onFound,
        onFailedToProcessBarcode: onFailed,
        barcodesBuilder: builder,
        barcodeFormats: formats,
        automaticallySwitchingImageFormatDuration: switching,
        customInputImageFormat: format,
      );

  testWidgets('notifies when the camera is ready and publishes preview size',
      (tester) async {
    CameraController? controller;
    final widget = preview(onReady: (c) => controller = c);

    await pumpApp(tester, widget);
    expect(widget.cameraPreviewSizeNotifier.value, Size.zero);
    await settle(tester);

    expect(controller, isNotNull);
    expect(widget.cameraPreviewSizeNotifier.value, const Size(640, 480));
    expect(find.byType(CameraPreview), findsOneWidget);
  });

  testWidgets('forwards camera frames to onCameraIsStreaming',
      (tester) async {
    final images = <CameraImage>[];
    await pumpApp(tester, preview(onStreaming: images.add));
    await settle(tester);

    fake.emitFrame(buildFrame());
    await settle(tester);

    expect(images, hasLength(1));
  });

  testWidgets('processes frames and exposes the found barcodes',
      (tester) async {
    mlkit.result = [qrJson(raw: 'https://example.com')];
    final found = <List<BarcodeX>>[];
    final built = <List<BarcodeX>>[];

    await pumpApp(
      tester,
      preview(
        onFound: found.add,
        builder: (context, barcodes) {
          built.add(barcodes);
          return Text('count=${barcodes.length}');
        },
      ),
    );
    await settle(tester);
    expect(find.text('count=0'), findsOneWidget);

    fake.emitFrame(buildFrame());
    await settle(tester);

    expect(found, hasLength(1));
    expect(found.single.single.barcode.rawValue, 'https://example.com');
    expect(find.text('count=1'), findsOneWidget);
  });

  testWidgets('passes the requested barcode formats to the scanner',
      (tester) async {
    await pumpApp(tester, preview(formats: [BarcodeFormat.qrCode]));
    await settle(tester);

    fake.emitFrame(buildFrame());
    await settle(tester);

    final args = mlkit.calls
        .firstWhere((c) => c.method == 'vision#startBarcodeScanner')
        .arguments as Map;
    expect(args['formats'], [BarcodeFormat.qrCode.rawValue]);
  });

  testWidgets('reports scanner failures to onFailedToProcessBarcode',
      (tester) async {
    mlkit.error = PlatformException(code: 'boom');
    final failures = <Object?>[];
    await pumpApp(
      tester,
      preview(onFailed: (image, e, s) => failures.add(e)),
    );
    await settle(tester);

    fake.emitFrame(buildFrame());
    await settle(tester);

    expect(failures, hasLength(1));
  });

  testWidgets('uses the custom input image format for the camera',
      (tester) async {
    await pumpApp(tester, preview(format: ImageFormatGroup.bgra8888));
    await settle(tester);

    expect(fake.initializedFormats, [ImageFormatGroup.bgra8888]);
  });

  testWidgets('uses the unknown image format when none is given',
      (tester) async {
    await pumpApp(tester, preview());
    await settle(tester);

    expect(fake.initializedFormats, [ImageFormatGroup.unknown]);
  });

  testWidgets('recreates the camera when the custom format changes',
      (tester) async {
    Widget app(ImageFormatGroup? format) => MaterialApp(
          navigatorObservers: [kCameraPreviewRouteObserver],
          home: Scaffold(body: preview(format: format)),
        );
    await tester.pumpWidget(app(ImageFormatGroup.nv21));
    await settle(tester);

    await tester.pumpWidget(app(ImageFormatGroup.yuv420));
    await settle(tester);

    expect(fake.initializedFormats,
        [ImageFormatGroup.nv21, ImageFormatGroup.yuv420]);
    expect(fake.createdCount, 2);
  });

  group('automatic image format switching', () {
    testWidgets('is disabled by default', (tester) async {
      await pumpApp(tester, preview());
      await settle(tester);

      await tester.pump(const Duration(seconds: 10));
      await settle(tester);

      expect(fake.createdCount, 1);
    });

    testWidgets('cycles through the image formats on every period',
        (tester) async {
      await pumpApp(
        tester,
        preview(switching: const Duration(seconds: 1)),
      );
      await settle(tester);

      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(seconds: 1));
        await settle(tester);
      }

      expect(fake.initializedFormats.take(7), [
        ImageFormatGroup.unknown,
        ImageFormatGroup.bgra8888,
        ImageFormatGroup.yuv420,
        ImageFormatGroup.jpeg,
        ImageFormatGroup.unknown,
        // wraps around to the first entry of the list.
        ImageFormatGroup.nv21,
        ImageFormatGroup.bgra8888,
      ]);
    });

    testWidgets('can be turned on and off while the widget is alive',
        (tester) async {
      Widget app(Duration d) => MaterialApp(
            navigatorObservers: [kCameraPreviewRouteObserver],
            home: Scaffold(body: preview(switching: d)),
          );
      await tester.pumpWidget(app(Duration.zero));
      await settle(tester);

      await tester.pumpWidget(app(const Duration(seconds: 1)));
      await tester.pump(const Duration(seconds: 1));
      await settle(tester);
      expect(fake.createdCount, 2);

      await tester.pumpWidget(app(Duration.zero));
      await tester.pump(const Duration(seconds: 5));
      await settle(tester);
      expect(fake.createdCount, 2);
    });

    testWidgets('pauses while the app is in the background', (tester) async {
      await pumpApp(
        tester,
        preview(switching: const Duration(seconds: 1)),
      );
      await settle(tester);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump(const Duration(seconds: 5));
      await settle(tester);
      expect(fake.createdCount, 1);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(const Duration(seconds: 1));
      await settle(tester);
      expect(fake.createdCount, 2);
    });

    testWidgets('stops when the widget is removed', (tester) async {
      await pumpApp(
        tester,
        preview(switching: const Duration(seconds: 1)),
      );
      await settle(tester);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));

      expect(tester.takeException(), isNull);
    });
  });
}
