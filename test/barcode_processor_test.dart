import 'package:camera/camera.dart';
import 'package:flutter_animated_barcode_scanner/flutter_animated_barcode_scanner.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
import 'package:flutter/services.dart';

import 'helpers/fake_camera_platform.dart';
import 'helpers/mlkit_mock.dart';

Future<void> _settle() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

CameraImage _image({int width = 4, int height = 4}) =>
    CameraImage.fromPlatformInterface(buildFrame(width: width, height: height));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MlKitBarcodeMock mlkit;
  late CameraController controller;
  late List<List<BarcodeX>> found;
  late List<Object?> failures;

  BarcodeProcessor build({
    InputImageFormat? format,
    List<BarcodeFormat>? formats,
  }) =>
      BarcodeProcessor(
        cameraController: controller,
        onBarcodesFound: found.add,
        onFailedToProcessBarcode: (image, e, s) => failures.add(e),
        inputImageFormat: format,
        barcodeFormats: formats,
      );

  setUp(() {
    mlkit = MlKitBarcodeMock()..install();
    controller = CameraController(
      const CameraDescription(
        name: 'fake',
        lensDirection: CameraLensDirection.back,
        sensorOrientation: 90,
      ),
      ResolutionPreset.low,
    );
    found = [];
    failures = [];
  });

  tearDown(() => mlkit.uninstall());

  test('reports the barcodes found in a frame', () async {
    mlkit.result = [qrJson(raw: 'hello')];
    final processor = build();

    processor.processImage(_image());
    await _settle();

    expect(found, hasLength(1));
    expect(found.single.single.barcode.rawValue, 'hello');
    expect(failures, isEmpty);
  });

  test('swaps width and height for landscape frames', () async {
    mlkit.result = [qrJson()];
    final processor = build();

    processor.processImage(_image(width: 8, height: 4));
    await _settle();

    expect(found.single.single.imageSize, const Size(4, 8));
  });

  test('keeps the size of portrait frames', () async {
    mlkit.result = [qrJson()];
    final processor = build();

    processor.processImage(_image(width: 4, height: 8));
    await _settle();

    expect(found.single.single.imageSize, const Size(4, 8));
  });

  test('reports an empty list when nothing is found', () async {
    mlkit.result = [];
    final processor = build();

    processor.processImage(_image());
    await _settle();

    expect(found, [isEmpty]);
  });

  test('ignores frames while another frame is being processed', () async {
    mlkit.result = [qrJson()];
    final processor = build();

    processor.processImage(_image());
    processor.processImage(_image());
    processor.processImage(_image());
    await _settle();

    expect(mlkit.startCount, 1);
    expect(found, hasLength(1));
  });

  test('accepts a new frame once the previous one is done', () async {
    mlkit.result = [qrJson()];
    final processor = build();

    processor.processImage(_image());
    await _settle();
    processor.processImage(_image());
    await _settle();

    expect(mlkit.startCount, 2);
    expect(found, hasLength(2));
  });

  test('forwards scanner errors to onFailedToProcessBarcode', () async {
    mlkit.error = PlatformException(code: 'boom');
    final processor = build();

    processor.processImage(_image());
    await _settle();

    expect(failures, hasLength(1));
    expect(failures.single, isA<PlatformException>());
    expect(found, [isEmpty]);
  });

  test('still works without an error callback', () async {
    mlkit.error = PlatformException(code: 'boom');
    final processor = BarcodeProcessor(
      cameraController: controller,
      onBarcodesFound: found.add,
    );

    processor.processImage(_image());
    await _settle();

    expect(found, [isEmpty]);
  });

  Map metadataOf(MlKitBarcodeMock m) {
    final args = m.calls
        .firstWhere((c) => c.method == 'vision#startBarcodeScanner')
        .arguments as Map;
    return (args['imageData'] as Map)['metadata'] as Map;
  }

  test('sends the sensor orientation and nv21 format by default', () async {
    mlkit.result = [];
    final processor = build();

    processor.processImage(_image());
    await _settle();

    final metadata = metadataOf(mlkit);
    expect(metadata['rotation'], 90);
    expect(metadata['image_format'], InputImageFormat.nv21.rawValue);
    expect(metadata['width'], 4.0);
    expect(metadata['height'], 4.0);
  });

  test('restricts the scanner to the requested formats', () async {
    mlkit.result = [];
    final processor = build(formats: [BarcodeFormat.qrCode]);

    processor.processImage(_image());
    await _settle();

    final args = mlkit.calls
        .firstWhere((c) => c.method == 'vision#startBarcodeScanner')
        .arguments as Map;
    expect(args['formats'], [BarcodeFormat.qrCode.rawValue]);
  });

  test('scans every format by default', () async {
    mlkit.result = [];
    final processor = build();

    processor.processImage(_image());
    await _settle();

    final args = mlkit.calls
        .firstWhere((c) => c.method == 'vision#startBarcodeScanner')
        .arguments as Map;
    expect(args['formats'], [BarcodeFormat.all.rawValue]);
  });

  test('converts frames to nv21 for a non-nv21 custom format', () async {
    mlkit.result = [];
    final processor = build(format: InputImageFormat.bgra8888);

    processor.processImage(_image());
    await _settle();

    expect(mlkit.startCount, 1);
    expect(failures, isEmpty);
    expect(metadataOf(mlkit)['image_format'],
        InputImageFormat.bgra8888.rawValue);
  });

  test('dispose closes the scanner', () async {
    final processor = build();

    await processor.dispose();

    expect(mlkit.closeCount, 1);
  });
}
