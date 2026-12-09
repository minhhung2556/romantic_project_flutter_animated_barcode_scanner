import 'package:camera/camera.dart';
import 'package:flutter_animated_barcode_scanner/src/utils/input_image_format_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_commons/google_mlkit_commons.dart';

void main() {
  group('InputImageFormat -> ImageFormatGroup', () {
    test('maps supported formats', () {
      expect(InputImageFormat.nv21.toCameraInputImageFormat,
          ImageFormatGroup.nv21);
      expect(InputImageFormat.bgra8888.toCameraInputImageFormat,
          ImageFormatGroup.bgra8888);
      expect(InputImageFormat.yuv420.toCameraInputImageFormat,
          ImageFormatGroup.yuv420);
      expect(InputImageFormat.yuv_420_888.toCameraInputImageFormat,
          ImageFormatGroup.yuv420);
    });

    test('returns null for formats without a camera equivalent', () {
      expect(InputImageFormat.yv12.toCameraInputImageFormat, isNull);
    });
  });

  group('ImageFormatGroup -> InputImageFormat', () {
    test('maps known groups', () {
      expect(ImageFormatGroup.bgra8888.toMLKitInputImageFormat,
          InputImageFormat.bgra8888);
      expect(ImageFormatGroup.yuv420.toMLKitInputImageFormat,
          InputImageFormat.yuv420);
      expect(ImageFormatGroup.nv21.toMLKitInputImageFormat,
          InputImageFormat.nv21);
    });

    test('falls back to nv21', () {
      expect(ImageFormatGroup.jpeg.toMLKitInputImageFormat,
          InputImageFormat.nv21);
      expect(ImageFormatGroup.unknown.toMLKitInputImageFormat,
          InputImageFormat.nv21);
    });
  });

  group('String -> ImageFormatGroup', () {
    test('maps known names', () {
      expect('bgra8888'.toCameraInputImageFormat, ImageFormatGroup.bgra8888);
      expect('yuv420'.toCameraInputImageFormat, ImageFormatGroup.yuv420);
      expect('nv21'.toCameraInputImageFormat, ImageFormatGroup.nv21);
      expect('jpeg'.toCameraInputImageFormat, ImageFormatGroup.jpeg);
    });

    test('maps anything else to unknown', () {
      expect('whatever'.toCameraInputImageFormat, ImageFormatGroup.unknown);
      expect(''.toCameraInputImageFormat, ImageFormatGroup.unknown);
    });
  });
}
