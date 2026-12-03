# Romantic Project - Flutter Animated Barcode Scanner for Mobile Apps

This package makes it super easy to add barcode scanning to your mobile app. It comes with an animated barcode finder that guides users and highlights each barcode found with rectangles.

![Demo](./demo.gif)

## Features

- **Easy to use:** a ready-to-use scanner widget with minimal setup.
- **Animated finder:** an animated viewfinder with moving corners and a scanning line, or a static one.
- **Barcode highlighting:** draws a rectangle around every detected barcode.
- **Three layout modes:** `square`, `fullscreen` and `fitToPicture`.
- **Customizable:** colors, strokes, durations and curves of the finder and the rectangles.
- **Many barcode formats:** powered by Google ML Kit, with optional filtering by format.
- **Lifecycle aware:** the camera stops and restarts with the app and route lifecycle.

## Platform setup

The package uses [`camera`](https://pub.dev/packages/camera) and [`google_mlkit_barcode_scanning`](https://pub.dev/packages/google_mlkit_barcode_scanning). Follow their setup guides for the minimum Android and iOS versions.

**iOS:** add a camera usage description to `ios/Runner/Info.plist`.

```xml
<key>NSCameraUsageDescription</key>
<string>This app needs the camera to scan barcodes.</string>
```

**All platforms:** register `kCameraPreviewRouteObserver` so the camera stops when the scanner screen is covered by another route.

```dart
MaterialApp(
  navigatorObservers: [kCameraPreviewRouteObserver],
  // ...
);
```

The [example](https://pub.dev/packages/flutter_animated_barcode_scanner/example) shows a complete screen with all three modes.

## Usage samples

The samples below cover options that the example does not show.

**Scan only some barcode formats**

```dart
BarcodeScannerPreview(
  originalPreferredOrientations: const [DeviceOrientation.portraitUp],
  barcodeFormats: const [BarcodeFormat.qrCode, BarcodeFormat.ean13],
  onBarcodesFound: (barcodes) {
    debugPrint(barcodes.first.barcode.rawValue);
  },
)
```

**Style the finder**

```dart
AnimatedBarcodeFinder(
  borderColor: Colors.amber,
  lineColor: Colors.amber,
  borderStrokeWidth: 3,
  lineAnimationDuration: const Duration(seconds: 2),
  lineAnimationCurve: Curves.easeInOut,
)
```

**Fix a blank or empty scan on some Android devices**

Some Android devices do not return images in the default format. Set the format for these devices, or let the package try several formats in turn.

```dart
BarcodeScannerPreview(
  originalPreferredOrientations: const [DeviceOrientation.portraitUp],
  customInputImageFormat: ImageFormatGroup.bgra8888,
  // Or cycle through the supported formats every 3 seconds.
  // automaticallySwitchingImageFormatDuration: const Duration(seconds: 3),
)
```

## Customization

### `BarcodeScannerPreviewWrapper`

| Parameter | Type | Default | Description |
|---|---|---|---|
| `barcodeScannerPreview` | `BarcodeScannerPreview` | required | The scanner preview to display. |
| `mode` | `BarcodeScannerPreviewMode` | `square` | Layout mode: `square`, `fullscreen` or `fitToPicture`. |
| `finderWidget` | `Widget?` | `null` | Widget drawn over the preview, usually an `AnimatedBarcodeFinder`. |

### `BarcodeScannerPreview`

| Parameter | Type | Default | Description |
|---|---|---|---|
| `originalPreferredOrientations` | `List<DeviceOrientation>` | required | The scanner forces portrait mode, then re-applies these orientations when it is closed. |
| `barcodesBuilder` | `BarcodesWidgetBuilder?` | `null` | Builds the widgets drawn over detected barcodes. |
| `barcodeFormats` | `List<BarcodeFormat>?` | `null` | Formats to detect. `null` detects all formats. |
| `onCameraIsReady` | `OnCameraIsReady?` | `null` | Called when the camera controller is ready. |
| `onCameraIsStreaming` | `OnCameraIsStreaming?` | `null` | Called for every camera frame. |
| `onBarcodesFound` | `OnBarcodesFound?` | `null` | Called when barcodes are detected. |
| `onFailedToProcessBarcode` | `OnFailedToProcessBarcode?` | `null` | Called when a frame fails to process. |
| `customInputImageFormat` | `ImageFormatGroup?` | `null` | Input image format, for devices that need a specific one. |
| `automaticallySwitchingImageFormatDuration` | `Duration` | `Duration.zero` | Android only. Interval for cycling through image formats. `Duration.zero` disables it. |

### `AnimatedBarcodeFinder`

`AnimatedBarcodeFinder.static` takes the same parameters except the animation durations and curves, and has no animation.

| Parameter | Type | Default | Description |
|---|---|---|---|
| `child` | `Widget?` | `null` | Widget shown inside the overlay, behind the finder frame. |
| `apertureEdge` | `double` | `48.0` | Margin on each side of the square finder area, measured from the shortest screen side. |
| `viewFinderEdge` | `double` | `32.0` | Size of each corner mark. |
| `borderColor` | `Color` | `Colors.white` | Color of the corner borders. |
| `borderStrokeWidth` | `double` | `2` | Stroke width of the corner borders. |
| `borderAnimationDuration` | `Duration` | `300 ms` | Duration of the border animation. |
| `borderAnimationCurve` | `Curve` | `Curves.easeInOutQuart` | Curve of the border animation. |
| `borderAnimationDelta` | `double` | `5` | Distance the borders move during the animation. |
| `hasLine` | `bool` | `true` | Whether to show the scanning line. |
| `lineColor` | `Color` | `Colors.white` | Color of the scanning line. |
| `lineStrokeWidth` | `double` | `2` | Stroke width of the scanning line. |
| `lineMargin` | `EdgeInsets` | `EdgeInsets.all(2)` | Margin between the scanning line and the frame. |
| `lineAnimationDuration` | `Duration` | `1000 ms` | Duration of one line sweep. |
| `lineAnimationCurve` | `Curve` | `Curves.easeInOutQuart` | Curve of the line sweep. |

### `BasicBarcodeRectangle`

| Parameter | Type | Default | Description |
|---|---|---|---|
| `cornerPoints` | `List<Offset>` | required | Corner points of the barcode, from `BarcodeX.cornerPoints`. |
| `imageSize` | `Size` | required | Size of the camera image, from `BarcodeX.imageSize`. |
| `color` | `Color` | required | Rectangle color. |
| `strokeWidth` | `double` | required | Rectangle stroke width. |

## Development environment

```
Flutter 3.50.1 (channel stable), Dart 3.14.0
```

Requires Flutter >= 3.47.0. This package uses [`material_ui`](https://pub.dev/packages/material_ui) instead of `package:flutter/material.dart`. If your app still imports `package:flutter/material.dart`, see the [migration guide](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui).
