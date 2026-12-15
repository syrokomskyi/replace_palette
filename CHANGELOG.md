# Changelog

All notable changes to the project `ReplacePalette` will be documented in this file.
See [Conventional Commits](https://conventionalcommits.org) for commit guidelines.

## Unreleased

- Fixed a performance pathology in `Dresser.dress`: the event loop was released every 60 pixels, so a photo spent nearly all the time in timer scheduling (minutes for a large image). The chunk is now 8192 pixels — still responsive, negligible overhead.
- Corrected color conversion for non-8-bit images by using normalized channels, promoted grayscale images to RGB/RGBA before applying an RGB palette, and recolored indexed images through their palette entries instead of corrupting pixel indices.
- Made `dressBytes` throw `FormatException` for unsupported or corrupted image bytes instead of a null-check error.
- Made file input asynchronous and documented mutation, alpha-preservation, and malformed-input contracts.
- Replaced the assertion-free integration test with golden comparisons and deterministic unit coverage.
- Made the golden image fixtures git-tracked test data so clean CI checkouts execute the same comparisons.
- Removed empty placeholder API files and corrected the example output message.
- Gave the heavy integration test an explicit timeout.

## 0.1.4

- Provided a link to [webduet.de](https://webduet.de "The Modern Planet-Scale Site for Your Ambitions") into `README`.
- Enhanced [Fresher's badge](https://github.com/signmotion/fresher).
- Upgraded dependencies.

## 0.1.3

- Changed the style for shields in `README`.
- Added a link to [Awesome Flutter](https://github.com/Solido/awesome-flutter) in `example/README`.
- Stabilized CI for tests.
- Excluded some folders from the analysis.
- Updated cover.

## 0.1.2

- Enhanced `README`: added an opening speech in Welcome section, What's New section, shorted sentences, added a link to [CodeTriangle](https://codetriage.com), replaced badges with supported platforms to <https://badgen.net/pub>, etc.
- Upgraded dependencies.

## 0.1.1

- Added a cover.

## 0.1.0

- Initial release.
