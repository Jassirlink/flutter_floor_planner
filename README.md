# Flutter Floor Planner

A lightweight Flutter package for building an offline, interactive 2D
floor-plan editor. The first version supports rectangular rooms and furniture
items on a logical canvas, not construction-grade CAD or 3D rendering.

## Features

- Reusable canvas with tap selection and draggable rectangular items
- Grid snapping and movement within the board
- Quarter-turn rotation and deletion
- Immutable layout model and a ChangeNotifier controller
- Versioned JSON import and export; no backend or network dependency

## Try the example locally

The reusable package targets Flutter 3.22+ and Dart 3.4+ without a Material
UI dependency. The example app uses the standalone Material UI package and
requires Flutter 3.47+ with Dart 3.12+. Use a current stable Flutter SDK to
run all repository checks. From this folder:

```sh
flutter pub get
cd example
flutter pub get
cd ..
dart format lib test example/lib
flutter analyze
flutter test
cd example
flutter create --platforms=android,ios,web .
flutter pub get
flutter run
```

The example includes Dart source and a pubspec; generate the platform wrappers
once on your development machine. Select an emulator or connected device first.

## Installation

When version 0.1.0 is available on pub.dev, add it in your Flutter application:

```sh
flutter pub add flutter_floor_planner
```

Or declare the following in your app's pubspec:

```yaml
dependencies:
  flutter_floor_planner: ^0.1.0
```

To preview unpublished source from a local checkout instead, use a path dependency:

```yaml
dependencies:
  flutter_floor_planner:
    path: ../flutter_floor_planner
```

## Basic usage

Then import and embed the canvas in a bounded widget (for example an Expanded
inside a Column). Create the controller in initState and dispose it with the
owning widget.

```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_floor_planner/flutter_floor_planner.dart';

final controller = FloorPlanController(
  plan: FloorPlan(width: 640, height: 480, items: [
    PlanItem(
      id: 'room',
      label: 'Living room',
      kind: PlanItemKind.room,
      x: 20,
      y: 20,
      width: 600,
      height: 440,
    ),
    PlanItem(
      id: 'sofa',
      label: 'Sofa',
      kind: PlanItemKind.furniture,
      x: 60,
      y: 80,
      width: 180,
      height: 80,
    ),
  ]),
);

// In build():
// Expanded(child: FloorPlanCanvas(controller: controller))

// When the user taps a rotate button:
// controller.rotateSelected();

// Save to local storage in your own app:
// final json = controller.exportJson();
// controller.importJson(json);
```

Coordinates are logical canvas units, not meters or feet. Canvas dimensions must be positive and at most 10,000 units, and grid spacing must be at least four units. Items can overlap.
Rooms are independent rectangles; moving a room does not move its furniture.
JSON storage is left to the integrating application.

## Development and publishing

This initial release is intended for lightweight, rectangular 2D layouts. Run the test and analyzer commands before
tagging a release. Verify the package name on pub.dev, confirm the repository
URL and license, review every file for private information, and run:

```sh
dart pub publish --dry-run
```

Publish only after reviewing the complete dry-run output and confirming all
tests pass. A successful dry-run is not itself a publication. First publication
requires a pub.dev account. In a clean checkout, an authorized maintainer can
run `dart pub publish` and review the confirmation.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for development guidelines. Useful
feedback, bug reports and focused pull requests are welcome.

## License

MIT. See [LICENSE](LICENSE).
