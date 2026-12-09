import 'dart:async';

import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

/// In-memory [CameraPlatform] used to test the package without a real camera.
class FakeCameraPlatform extends CameraPlatform
    with MockPlatformInterfaceMixin {
  FakeCameraPlatform({
    this.cameras = const [
      CameraDescription(
        name: 'fake-back',
        lensDirection: CameraLensDirection.back,
        sensorOrientation: 90,
      ),
    ],
  });

  List<CameraDescription> cameras;
  bool throwOnAvailableCameras = false;
  Size previewSize = const Size(640, 480);

  int createdCount = 0;
  final List<ImageFormatGroup> initializedFormats = [];
  final List<int> disposedIds = [];
  int pausePreviewCount = 0;
  int resumePreviewCount = 0;
  DeviceOrientation? lockedOrientation;

  final _frames = StreamController<CameraImageData>.broadcast();

  void emitFrame(CameraImageData data) => _frames.add(data);

  @override
  Future<List<CameraDescription>> availableCameras() async {
    if (throwOnAvailableCameras) {
      throw CameraException('error', 'no camera');
    }
    return cameras;
  }

  @override
  Future<int> createCamera(
    CameraDescription cameraDescription,
    ResolutionPreset? resolutionPreset, {
    bool enableAudio = false,
  }) async =>
      ++createdCount;

  @override
  Future<void> initializeCamera(
    int cameraId, {
    ImageFormatGroup imageFormatGroup = ImageFormatGroup.unknown,
  }) async {
    initializedFormats.add(imageFormatGroup);
  }

  @override
  Stream<CameraInitializedEvent> onCameraInitialized(int cameraId) =>
      Stream.value(
        CameraInitializedEvent(
          cameraId,
          previewSize.width,
          previewSize.height,
          ExposureMode.auto,
          false,
          FocusMode.auto,
          false,
        ),
      );

  @override
  Stream<DeviceOrientationChangedEvent> onDeviceOrientationChanged() =>
      const Stream.empty();

  @override
  Future<void> lockCaptureOrientation(
    int cameraId,
    DeviceOrientation orientation,
  ) async {
    lockedOrientation = orientation;
  }

  @override
  bool supportsImageStreaming() => true;

  @override
  Stream<CameraImageData> onStreamedFrameAvailable(
    int cameraId, {
    CameraImageStreamOptions? options,
  }) =>
      _frames.stream;

  @override
  Future<void> pausePreview(int cameraId) async => pausePreviewCount++;

  @override
  Future<void> resumePreview(int cameraId) async => resumePreviewCount++;

  @override
  Future<void> dispose(int cameraId) async => disposedIds.add(cameraId);

  @override
  Widget buildPreview(int cameraId) =>
      SizedBox(key: ValueKey('preview-$cameraId'), width: 10, height: 10);
}

/// Builds a [CameraImageData] with NV21-like (1 Y plane + 2 chroma planes)
/// layout. The pixel values are `index % 256` so tests can predict them.
CameraImageData buildFrame({
  int width = 4,
  int height = 4,
  ImageFormatGroup group = ImageFormatGroup.yuv420,
}) {
  Uint8List bytes(int n, [int seed = 0]) =>
      Uint8List.fromList(List.generate(n, (i) => (i + seed) % 256));
  return CameraImageData(
    format: CameraImageFormat(group, raw: 35),
    width: width,
    height: height,
    planes: [
      CameraImagePlane(
        bytes: bytes(width * height),
        bytesPerRow: width,
        bytesPerPixel: 1,
      ),
      CameraImagePlane(
        bytes: bytes(width * height ~/ 2, 100),
        bytesPerRow: width,
        bytesPerPixel: 1,
      ),
      CameraImagePlane(
        bytes: bytes(width * height ~/ 2, 200),
        bytesPerRow: width,
        bytesPerPixel: 1,
      ),
    ],
  );
}
