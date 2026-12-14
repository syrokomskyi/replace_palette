# Example

This example demonstrates `replace_palette` in a single-file Dart program: the colorful swirl fixture is recolored against two bundled palettes — black-and-white and Faber-Castell 36.

## Prerequisites

- A Dart SDK matching the package constraint in `pubspec.yaml`.
- Package dependencies installed in the repository root.

## Run

From the package repository root:

```sh
dart pub get
cd example && dart main.dart
```

The program reads `example/data/colorful_swirl.webp` plus the palettes in `example/palettes/` and writes the recolored PNGs into `_output/` at the repository root — the same images displayed in the package README. The example source is `example/main.dart`; it resolves the package through the repository root rather than its own `pubspec.yaml`.
