import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animated_barcode_scanner/flutter_animated_barcode_scanner.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Lets pending microtasks and post-frame callbacks run.
Future<void> settle(WidgetTester tester, [int frames = 6]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Pumps [child] inside a [MaterialApp] that registers the camera route
/// observer, like an app using this package must do.
Future<void> pumpApp(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    MaterialApp(
      navigatorObservers: [kCameraPreviewRouteObserver],
      home: Scaffold(body: child),
    ),
  );
}

/// Builds a [CameraController] for the [CameraControllerBuilder] parameter.
Future<CameraController> Function() controllerBuilder({
  ImageFormatGroup? format,
}) =>
    () async => CameraController(
          const CameraDescription(
            name: 'fake-back',
            lensDirection: CameraLensDirection.back,
            sensorOrientation: 90,
          ),
          ResolutionPreset.low,
          imageFormatGroup: format,
        );

/// Records the orientations requested through `SystemChrome`.
class OrientationRecorder {
  final List<List<String>> calls = [];

  void install() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemChrome.setPreferredOrientations') {
        calls.add(List<String>.from(call.arguments as List));
      }
      return null;
    });
  }

  void uninstall() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  }
}
