import 'package:camera/camera.dart';
import 'dart:ui';

import 'package:flutter_animated_barcode_scanner/src/processor/camera_image_extension.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_camera_platform.dart';

CameraImage _image({int width = 4, int height = 4}) =>
    CameraImage.fromPlatformInterface(
      buildFrame(width: width, height: height),
    );

void main() {
  test('size returns the image width and height', () {
    expect(_image(width: 6, height: 4).size, const Size(6, 4));
  });

  group('getOriginalImageBytes', () {
    test('starts with the bytes of all planes in order', () {
      final image = _image();
      final expected = <int>[
        for (final p in image.planes) ...p.bytes,
      ];

      final bytes = image.getOriginalImageBytes;

      expect(bytes.length, greaterThanOrEqualTo(expected.length));
      expect(bytes.sublist(0, expected.length), expected);
    });
  });

  group('getNv21ImageBytes', () {
    test('produces width * height * 1.5 bytes', () {
      expect(_image().getNv21ImageBytes.length, 24);
      expect(_image(width: 8, height: 6).getNv21ImageBytes.length, 72);
    });

    test('copies the Y plane first, then interleaves V and U', () {
      final image = _image();
      final nv21 = image.getNv21ImageBytes;
      final y = image.planes[0].bytes;
      final u = image.planes[1].bytes;
      final v = image.planes[2].bytes;

      expect(nv21.sublist(0, 16), y);
      // 2x2 chroma samples; row stride is 4 bytes, pixel stride is 1.
      final expectedUv = <int>[];
      for (var row = 0; row < 2; row++) {
        for (var col = 0; col < 2; col++) {
          expectedUv
            ..add(v[row * 4 + col])
            ..add(u[row * 4 + col]);
        }
      }
      expect(nv21.sublist(16), expectedUv);
    });
  });
}
