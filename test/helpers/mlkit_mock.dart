import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Mocks the `google_mlkit_barcode_scanning` method channel.
class MlKitBarcodeMock {
  static const channel = MethodChannel('google_mlkit_barcode_scanning');

  /// Barcodes (as platform JSON) returned by `vision#startBarcodeScanner`.
  List<Map<String, dynamic>> result = [];

  /// When set, `vision#startBarcodeScanner` throws it.
  PlatformException? error;

  final List<MethodCall> calls = [];

  int get startCount =>
      calls.where((c) => c.method == 'vision#startBarcodeScanner').length;
  int get closeCount =>
      calls.where((c) => c.method == 'vision#closeBarcodeScanner').length;

  void install() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (call.method == 'vision#startBarcodeScanner') {
        if (error != null) throw error!;
        return result;
      }
      return null;
    });
  }

  void uninstall() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  }
}

/// A QR code (type 0 = unknown value type) in the platform JSON format.
Map<String, dynamic> qrJson({
  String raw = 'hello',
  int left = 10,
  int top = 20,
  int right = 110,
  int bottom = 120,
}) =>
    {
      'type': 0,
      'format': 256, // BarcodeFormat.qrCode raw value
      'displayValue': raw,
      'rawValue': raw,
      'rawBytes': null,
      'rect': {'left': left, 'top': top, 'right': right, 'bottom': bottom},
      'points': [
        {'x': left, 'y': top},
        {'x': right, 'y': top},
        {'x': right, 'y': bottom},
        {'x': left, 'y': bottom},
      ],
    };
