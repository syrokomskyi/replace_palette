# Changelog

All notable changes to this project are documented here. Entries are grouped by type; repetitive documentation, CI, and dependency-only maintenance is summarized.

## Unreleased

## 1.1.0

### Changed

- Raised the minimum Dart SDK constraint to `>=3.14.0 <4.0.0` for the current runtime dependency line.
- Updated fleet-internal dependency constraints to the new published line: `uni_color_model` `^1.1.0`, `uni_color_name` `^1.1.0`.
- Updated development dependency constraints: `test` `^1.34.0`.

## 1.0.0

### Changed

- Advanced the package to the 1.x stabilization baseline as part of the fleet-wide major version reset.
- Narrowed the `uni_color_model` and `uni_color_name` constraints to the 1.x stabilization line for publication, preventing mixed 0.x/1.x resolution across the fleet API surface.
- Made file input asynchronous and documented mutation, alpha-preservation, and malformed-input contracts.

### Fixed

- Fixed a severe performance pathology in `Dresser.dress`: the event loop was released every 60 pixels, so large photos spent most of the time in timer scheduling. The chunk is now 8192 pixels, keeping the operation responsive with negligible overhead.
- Corrected color conversion for non-8-bit images by using normalized channels.
- Grayscale images are promoted to RGB/RGBA before applying an RGB palette.
- Indexed images are recolored through their palette entries instead of corrupting pixel indices.
- `dressBytes` now throws `FormatException` for unsupported or corrupted image bytes instead of a null-check error.
- Replaced assertion-free integration coverage with golden comparisons and deterministic unit coverage.
- Made golden image fixtures git-tracked test data so clean CI checkouts execute the same comparisons.
- Removed empty placeholder API files and corrected the example output message.
- Gave the heavy integration test an explicit timeout.

## 0.1.4

### Docs

- Added the webduet.de link and refreshed the Fresher badge.

### CI/Infra

- Upgraded dependencies.

## 0.1.3

### Docs

- Updated shields, cover art, and the example README.

### CI/Infra

- Stabilized CI test execution and narrowed analysis exclusions.

## 0.1.2

### Docs

- Iterated on README presentation and platform metadata.

### CI/Infra

- Upgraded dependencies.

## 0.1.1

### Docs

- Added cover artwork.

## 0.1.0

### Added

- Initial release.
