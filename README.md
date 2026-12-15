[warpgogol®](https://warpgogol.com) ![](https://raw.githubusercontent.com/syrokomskyi/replace_palette/master/images/warpgogol-mark.png) open engineering

Recolor images to a fixed palette in Dart: every pixel is replaced by the nearest palette color, with color-model-aware distance and per-color caching.
The palette is the contract — output colors come exclusively from it, so palette choice defines the artistic result.

API fingerprint:

```dart
final palette = UniPalette<int>.file('my_palette.json', ColorModel.rgb);
final dresser = const Dresser();
final image = await dresser.dressFile(File('source.webp'), palette);
```

[![Pub version](https://img.shields.io/pub/v/replace_palette.svg)](https://pub.dev/packages/replace_palette)
[![CI](https://github.com/syrokomskyi/replace_palette/actions/workflows/dart-ci.yml/badge.svg)](https://github.com/syrokomskyi/replace_palette/actions/workflows/dart-ci.yml)
[![Pub points](https://img.shields.io/pub/points/replace_palette)](https://pub.dev/packages/replace_palette/score)

[pub.dev](https://pub.dev/packages/replace_palette) | [API reference](https://pub.dev/documentation/replace_palette/latest/) | [Repository](https://github.com/syrokomskyi/replace_palette) | [License](https://github.com/syrokomskyi/replace_palette/blob/master/LICENSE)

## Quick start

### For coding agents

Copy a task into your coding agent.

**Integrate the package:**

```text
Add the Dart package `replace_palette` to this project.

Inspect the installed package version and public API. Use `package:replace_palette/replace_palette.dart` and the package's `Dresser` class instead of handwritten pixel-mapping code while preserving existing behavior. Handle relevant failures and resource ownership. Add a minimal working example and relevant tests.

Run static analysis and tests. Report the package version, changed files, and verification results.
```

**Recolor sprite assets to a limited palette:**

```text
Recolor image assets to a fixed color palette with `replace_palette` in a Dart application.

Load a palette from JSON, convert source images to the nearest palette colors, write the results as PNG files, and use small existing or newly created image fixtures.

Inspect the installed package version and public API before changing code. Preserve existing behavior, handle relevant failures and resource ownership, and make any required project changes. Keep the implementation self-contained, add or update a minimal working example and relevant tests, then run static analysis and tests. Report the package version, changed files, and verification results.
```

### Deterministic setup

Install the package:

```sh
dart pub add replace_palette
```

Import it:

```dart
import 'dart:convert';

import 'package:replace_palette/replace_palette.dart';
import 'package:uni_color_name/uni_color_name.dart';
```

Recolor an embedded one-pixel PNG with an in-memory two-color palette:

```dart
final palette = UniPalette<int>.iterableInt(
  [0xff000000, 0xffffffff],
  ColorModel.rgb,
);
final pngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJ'
  'AAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);
final image = await const Dresser().dressBytes(pngBytes, palette);
print('${image.width}x${image.height}');
```

```text
1x1
```

The embedded bytes make the smoke path reproducible without asset files. Use `UniPalette.file` and `dressFile` for real palette and image files.

## Capability map

| Member | Kind | Description |
| --- | --- | --- |
| `Dresser` | class | Entry point; constructed with the color-distance strategy. |
| `dress` | method | Mutates and returns a decoded `Image`, recoloring RGB channels frame by frame and pixel by pixel. |
| `dressBytes` | method | Decodes image bytes and recolors them; undecodable bytes throw `FormatException`. |
| `dressFile` | method | Reads an image file and recolors it. |
| `distance` | parameter | The color-distance strategy; `RgbColorSquareDistance` by default. |
| `UniPalette` | dependency | Palette type supplied by `uni_color_name`; loaded from JSON arrays of color triplets. |

Internals worth knowing: nearest colors are resolved through `uni_color_name`, every resolved color is cached, and the loop yields to the event queue every 8192 pixels so Flutter UI stays responsive.

## Usage

The examples assume the imports:

```dart
import 'dart:io';

import 'package:image/image.dart';
import 'package:replace_palette/replace_palette.dart';
import 'package:uni_color_name/uni_color_name.dart';
```

### What the transformation looks like

The source image — a colorful swirl:

![Source image — a colorful swirl](https://raw.githubusercontent.com/syrokomskyi/replace_palette/master/images/colorful_swirl.webp)

Recolored to the Faber-Castell 36 palette:

![Result with the Faber-Castell 36 palette](https://raw.githubusercontent.com/syrokomskyi/replace_palette/master/images/colorful_swirl_faber_castell_36.png)

Recolored to a black-and-white palette:

![Result with the black-and-white palette](https://raw.githubusercontent.com/syrokomskyi/replace_palette/master/images/colorful_swirl_black_white.png)

The palette alone decides the character of the output: the same source reads as a colored-pencil drawing or as high-contrast monochrome.

### Palette files

A palette is a JSON array of RGB triplets:

```json
[
  [0, 0, 0],
  [255, 255, 255]
]
```

Load it through `UniPalette` from the `uni_color_name` package, naming the color model the triplets are expressed in.

### Recoloring images

```dart
final palette = UniPalette<int>.file('palettes/faber_castell_36.json', ColorModel.rgb);

// from a file — any format the `image` package decodes
final image = await const Dresser().dressFile(File('colorful_swirl.webp'), palette);

// from bytes already in memory
final image2 = await const Dresser().dressBytes(bytes, palette);

File('result.png').writeAsBytesSync(encodePng(image));
```

`dress` mutates and returns the supplied decoded image: RGB channels are replaced in place, alpha is preserved, and the caller picks the output encoder. Channel values are normalized, so non-indexed 8-bit, 16-bit, and floating-point RGB/RGBA images keep their storage format while their colors are compared in the palette's 8-bit RGB space. Grayscale sources are promoted in place to RGB or RGBA because one- and two-channel storage cannot represent a colored palette. Indexed images keep their pixel indices; their palette entries are recolored. Animated multi-frame sources are recolored frame by frame.

Use the capability map for the complete API surface. Generated API documentation gives member-level signatures.

## Contracts and limitations

The library imports `dart:io` for its file entry points and therefore runs on the Dart VM and Flutter, not in the browser — even though the byte- and image-level operations are platform-neutral.

`dressBytes` throws `FormatException` when the `image` package cannot decode the supplied bytes. File-system failures from `dressFile` are not hidden or converted.

Recoloring is a per-pixel nearest-color search: cost scales with pixel count, and the cache pays off exactly when the source reuses colors — photographic sources with millions of distinct colors are the slow path.

The distance strategy decides what "nearest" means. The default squared-RGB distance is fast and model-naive; perceptual uniformity is a property of the distance and palette model you choose, not of the package.

## Verification

CI runs on Dart stable on Ubuntu. The workflow checks formatting, runs static analysis, and executes unit tests.

The workflow does not measure coverage, test the lower Dart SDK bound, or run matrix builds across operating systems.

See [Dart CI](https://github.com/syrokomskyi/replace_palette/actions/workflows/dart-ci.yml) and the [test suite](https://github.com/syrokomskyi/replace_palette/tree/master/test).

## Contributing

Read [CONTRIBUTING.md](https://github.com/syrokomskyi/replace_palette/blob/master/CONTRIBUTING.md) before opening a pull request. Use [GitHub issues](https://github.com/syrokomskyi/replace_palette/issues) for bug reports and feature proposals.

## Acknowledgements

No additional acknowledgements are recorded for this package.

## License and attribution

This package is distributed under the [MIT License](https://github.com/syrokomskyi/replace_palette/blob/master/LICENSE).

Originally created by Andrii Syrokomskyi.
Maintained by Warpgogol as part of Warpgogol Open Engineering.

Maintained using [fresher](https://github.com/syrokomskyi/fresher).

**Small tools. Serious engineering.**

Read the source. Run the tests. Decide for yourself.

[warpgogol®](https://warpgogol.com) ![](https://raw.githubusercontent.com/syrokomskyi/replace_palette/master/images/warpgogol-mark.png) open engineering
