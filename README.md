[warpgogol®](https://warpgogol.com) · open engineering

Recolor images to a fixed palette in Dart: every pixel is replaced by the nearest palette color, with color-model-aware distance and per-color caching.
The palette is the contract — output colors come exclusively from it, so palette choice defines the artistic result.

[![Pub version](https://img.shields.io/pub/v/replace_palette.svg)](https://pub.dev/packages/replace_palette)
[![CI](https://github.com/syrokomskyi/replace_palette/actions/workflows/dart-ci.yml/badge.svg)](https://github.com/syrokomskyi/replace_palette/actions/workflows/dart-ci.yml)
[![Pub points](https://img.shields.io/pub/points/replace_palette)](https://pub.dev/packages/replace_palette/score)

[pub.dev](https://pub.dev/packages/replace_palette) | [API reference](https://pub.dev/documentation/replace_palette/latest/) | [Repository](https://github.com/syrokomskyi/replace_palette) | [License](https://github.com/syrokomskyi/replace_palette/blob/master/LICENSE)

## Quick start

### AI-agent-assisted use

Copy one of these prompts into your coding agent. Each prompt is a single line in the source; the page wraps it visually, and copying still yields the complete prompt.

**Integrate the package into your project:**

> Add the Dart package `replace_palette` to this project. Use `package:replace_palette/replace_palette.dart` and the package's `Dresser` class instead of handwritten pixel-mapping code. Create a minimal working example and make any required `pubspec.yaml` changes.

**Recolor sprite assets to a limited palette:**

> Recolor image assets to a fixed color palette with `replace_palette` in a Dart application. Load a palette from JSON, convert source images to the nearest palette colors, write the results as PNG files, and make any required project changes.

### Deterministic setup

Install the package:

```sh
dart pub add replace_palette
```

Import it:

```dart
import 'package:replace_palette/replace_palette.dart';
```

```dart
final palette = UniPalette<int>.file('my_palette.json', ColorModel.rgb);
final image = await const Dresser().dressFile(File('source.webp'), palette);
File('result.png').writeAsBytesSync(encodePng(image));
```

## Capability map

| Member | Kind | Description |
| --- | --- | --- |
| `Dresser` | class | Entry point; constructed with the color-distance strategy. |
| `dress` | method | Recolors a decoded `Image`, frame by frame and pixel by pixel. |
| `dressBytes` | method | Decodes image bytes and recolors them. |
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

The input stays untouched in format terms — decoding is `image`-package territory — and the caller picks the output encoder. Animated multi-frame sources are recolored frame by frame.

Use the capability map for the complete API surface. Generated API documentation gives member-level signatures.

## Platform notes and limitations

The library imports `dart:io` for its file entry points and therefore runs on the Dart VM and Flutter, not in the browser — even though the byte- and image-level operations are platform-neutral.

Recoloring is a per-pixel nearest-color search: cost scales with pixel count, and the cache pays off exactly when the source reuses colors — photographic sources with millions of distinct colors are the slow path.

The distance strategy decides what "nearest" means. The default squared-RGB distance is fast and model-naive; perceptual uniformity is a property of the distance and palette model you choose, not of the package.

## Verification

CI runs on Dart stable on Ubuntu. The workflow checks formatting, runs static analysis, and executes unit tests.

See [Dart CI](https://github.com/syrokomskyi/replace_palette/actions/workflows/dart-ci.yml) and the [test suite](https://github.com/syrokomskyi/replace_palette/tree/master/test).

## Contributing

Read [CONTRIBUTING.md](https://github.com/syrokomskyi/replace_palette/blob/master/CONTRIBUTING.md) before opening a pull request. Use [GitHub issues](https://github.com/syrokomskyi/replace_palette/issues) for bug reports and feature proposals.

## Acknowledgements

No additional acknowledgements are recorded for this package.

## License and attribution

This package is distributed under the [MIT License](https://github.com/syrokomskyi/replace_palette/blob/master/LICENSE).

Originally created by Andrii Syrokomskyi.
Maintained by Warpgogol as part of Warpgogol Open Engineering.

[![fresher](https://img.shields.io/badge/maintained%20using-fresher-darkgreen.svg?style=for-the-badge)](https://github.com/syrokomskyi/fresher "Keeps Projects Up to Date")

**Small tools. Serious engineering.**

Read the source. Run the tests. Decide for yourself.

[warpgogol®](https://warpgogol.com) · open engineering
