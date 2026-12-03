## [3.0.0] - 04/12/2026

* **Breaking Changes**:
  * Requires Flutter 3.47.0 or newer and Dart 3.13.0 or newer.
  * Migrated from `package:flutter/material.dart` to the standalone [`material_ui`](https://pub.dev/packages/material_ui) package, following the [official migration guide](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui). Apps must depend on `material_ui` (it is pulled in transitively).
* **Improvements**:
  * Verified with Flutter 3.50.1 (Dart 3.14.0).
  * `flutter analyze` reports no issues.
* **Tests**:
  * Added widget tests for `AnimatedBarcodeFinder` and `BasicBarcodeRectangle`.
* **Example**:
  * Migrated to `material_ui` and removed unused imports.
  * Upgraded the Android project (Gradle 9.5.0, Android Gradle Plugin 9.3.1, Kotlin 2.4.20) to build with Flutter 3.50.1.
  * Refreshed `demo.gif`, recorded on a foldable device (Pixel 9 Pro Fold emulator).

## [2.0.0] - 14/10/2025

* **Breaking Changes**: 
  * Upgraded dependencies to their latest versions.
  * The library now enforces its default camera controller to simplify usage and improve stability. This change provides the following benefits:
    * Simplified API, making the scanner easier to implement.
    * Automatic camera lifecycle management handled by the library.
    * The back camera is now the only option, targeting the most common use case.
* **New Features**:
  * Added `BarcodeScannerPreview.customInputImageFormat` to allow customizing the input image format on a per-device model basis. This addresses issues on certain Android devices that do not default to the `nv21` format.
* **Performance Improvements**:
  * Optimized resource usage by automatically managing the camera's state (start, stop, re-initialize) in response to the application and screen lifecycle events.

## [1.0.0] - 17/12/2024

* First release version.
