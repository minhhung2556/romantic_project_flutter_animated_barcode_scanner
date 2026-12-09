import 'package:camera/camera.dart';
import 'package:camera_platform_interface/camera_platform_interface.dart'
    as platform;
import 'package:flutter/services.dart';
import 'package:flutter_animated_barcode_scanner/flutter_animated_barcode_scanner.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/fake_camera_platform.dart';
import 'helpers/pump_helpers.dart';

void main() {
  late FakeCameraPlatform fake;
  late OrientationRecorder orientations;
  late List<CameraController> ready;
  late List<CameraImage> streamed;

  CameraPreviewWrapper wrapper({
    Widget? child,
    Widget? initializing,
    List<DeviceOrientation> original = const [DeviceOrientation.landscapeLeft],
  }) =>
      CameraPreviewWrapper(
        cameraControllerBuilder: controllerBuilder(),
        originalPreferredOrientations: original,
        onCameraIsReady: ready.add,
        onCameraIsStreaming: streamed.add,
        placeHolderCameraInitializing: initializing,
        child: child,
      );

  setUp(() {
    fake = FakeCameraPlatform();
    platform.CameraPlatform.instance = fake;
    orientations = OrientationRecorder()..install();
    ready = [];
    streamed = [];
  });

  tearDown(() => orientations.uninstall());

  testWidgets('shows the initializing placeholder, then the camera preview',
      (tester) async {
    await pumpApp(tester, wrapper(initializing: const Text('loading')));
    expect(find.text('loading'), findsOneWidget);
    expect(find.byType(CameraPreview), findsNothing);

    await settle(tester);

    expect(find.text('loading'), findsNothing);
    expect(find.byType(CameraPreview), findsOneWidget);
    expect(ready, hasLength(1));
    expect(ready.single.value.isInitialized, isTrue);
    expect(ready.single.value.isStreamingImages, isTrue);
  });

  testWidgets('shows a default placeholder while initializing',
      (tester) async {
    await pumpApp(tester, wrapper());

    expect(find.byType(Container), findsWidgets);
    expect(find.byType(CameraPreview), findsNothing);
    await settle(tester);
  });

  testWidgets('forces portrait and locks the capture orientation',
      (tester) async {
    await pumpApp(tester, wrapper());
    await settle(tester);

    expect(orientations.calls.first, ['DeviceOrientation.portraitUp']);
    expect(fake.lockedOrientation, DeviceOrientation.portraitUp);
  });

  testWidgets('passes the child to the camera preview', (tester) async {
    await pumpApp(tester, wrapper(child: const Text('overlay')));
    await settle(tester);

    expect(find.text('overlay'), findsOneWidget);
  });

  testWidgets('forwards streamed frames to onCameraIsStreaming',
      (tester) async {
    await pumpApp(tester, wrapper());
    await settle(tester);

    fake.emitFrame(buildFrame());
    await settle(tester);

    expect(streamed, hasLength(1));
    expect(streamed.single.width, 4);
  });

  testWidgets('shows a message when no camera is available', (tester) async {
    fake.cameras = [];
    await pumpApp(tester, wrapper());
    await settle(tester);

    expect(find.text('Camera is not available!'), findsOneWidget);
    expect(ready, isEmpty);
    expect(fake.createdCount, 0);
  });

  testWidgets('shows the unavailable placeholder when no camera is available',
      (tester) async {
    fake.cameras = [];
    await pumpApp(
      tester,
      CameraPreviewWrapper(
        cameraControllerBuilder: controllerBuilder(),
        originalPreferredOrientations: const [],
        onCameraIsReady: ready.add,
        onCameraIsStreaming: streamed.add,
        placeHolderCameraUnavailable: const Text('no camera'),
        placeHolderCameraInitializing: const Text('loading'),
      ),
    );
    await settle(tester);

    expect(find.text('no camera'), findsOneWidget);
    expect(find.text('loading'), findsNothing);
  });

  testWidgets('shows a message when listing cameras fails', (tester) async {
    fake.throwOnAvailableCameras = true;
    await pumpApp(tester, wrapper());
    await settle(tester);

    expect(find.text('Camera is not available!'), findsOneWidget);
    expect(ready, isEmpty);
  });

  testWidgets('releases the camera and restores orientations on dispose',
      (tester) async {
    await pumpApp(
      tester,
      wrapper(original: const [DeviceOrientation.landscapeRight]),
    );
    await settle(tester);

    await tester.pumpWidget(const SizedBox());
    await settle(tester);

    expect(fake.disposedIds, [1]);
    expect(orientations.calls.last, ['DeviceOrientation.landscapeRight']);
  });

  testWidgets('disposes the camera when another route is pushed and '
      'sets it up again when popped', (tester) async {
    await pumpApp(tester, wrapper());
    await settle(tester);
    expect(fake.createdCount, 1);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(
      MaterialPageRoute<void>(builder: (_) => const Scaffold()),
    );
    await tester.pump();
    await settle(tester, 12);

    expect(fake.disposedIds, [1]);

    navigator.pop();
    await tester.pump();
    await settle(tester, 12);

    expect(fake.createdCount, 2);
    expect(ready, hasLength(2));
    expect(find.byType(CameraPreview), findsOneWidget);
  });

  testWidgets('keeps the running camera when the app is resumed',
      (tester) async {
    await pumpApp(tester, wrapper());
    await settle(tester);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(tester);

    expect(fake.createdCount, 1);
    expect(find.byType(CameraPreview), findsOneWidget);
  });

  testWidgets('resumes a paused preview when the app is resumed',
      (tester) async {
    await pumpApp(tester, wrapper());
    await settle(tester);
    await ready.single.pausePreview();

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(tester);

    expect(fake.resumePreviewCount, 1);
  });

  test('kCameraPreviewRouteObserver is a single shared route observer', () {
    expect(kCameraPreviewRouteObserver, isA<RouteObserver<ModalRoute>>());
  });
}
