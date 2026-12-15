part of '../replace_palette.dart';

int _normalizedToInt8(num value) => (value.clamp(0, 1) * 255).round();

/// Dresses a new color palette on the image.
class Dresser {
  /// TODO(sign): Choice the color model.
  const Dresser({this.distance = const RgbColorSquareDistance<int>()});

  final ColorDistance distance;

  /// Replaces all colors in the [source] with the nearest colors
  /// from the [palette].
  Future<Image> dress(Image source, UniPalette<int> palette) async {
    final colorName = UniColorName(palette);
    final cache = <int, RgbInt8Color>{};

    RgbInt8Color closest(int r, int g, int b) {
      final color = RgbInt8Color.rgb(r, g, b);
      return cache.putIfAbsent(
        color.int24,
        () => colorName.closest(color, distance).rgbInt8Color,
      );
    }

    var i = 0;
    for (final frame in source.frames) {
      if (frame.palette == null && frame.numChannels < 3) {
        final converted = frame.convert(
          numChannels: frame.hasAlpha ? 4 : 3,
          noAnimation: true,
        );
        frame.data = converted.data;
      }

      final indexedPalette = frame.palette;
      if (indexedPalette != null) {
        final maxChannel = indexedPalette.maxChannelValue;
        final channelScale = maxChannel / 255;
        for (var index = 0; index < indexedPalette.numColors; ++index) {
          final c = closest(
            _normalizedToInt8(indexedPalette.getRed(index) / maxChannel),
            _normalizedToInt8(indexedPalette.getGreen(index) / maxChannel),
            _normalizedToInt8(indexedPalette.getBlue(index) / maxChannel),
          );
          indexedPalette.setRgb(
            index,
            c.r * channelScale,
            c.g * channelScale,
            c.b * channelScale,
          );

          ++i;
          if (i % 8192 == 0) {
            await Future<dynamic>.delayed(const Duration(microseconds: 0));
          }
        }
        continue;
      }

      for (final p in frame) {
        final c = closest(
          _normalizedToInt8(p.rNormalized),
          _normalizedToInt8(p.gNormalized),
          _normalizedToInt8(p.bNormalized),
        );
        p
          ..rNormalized = c.r / 255
          ..gNormalized = c.g / 255
          ..bNormalized = c.b / 255;

        // to release the UI;
        // a timer yield costs ~1 ms, so the chunk should be large enough
        // to keep the overhead negligible yet small enough to stay responsive
        ++i;
        if (i % 8192 == 0) {
          await Future<dynamic>.delayed(const Duration(microseconds: 0));
        }
      }
    }

    return source;
  }

  /// Replaces all colors in the [source] with the nearest colors
  /// from the [palette].
  Future<Image> dressBytes(Uint8List source, UniPalette<int> palette) async {
    final image = decodeImage(source);
    if (image == null) {
      throw const FormatException('Unsupported or corrupted image bytes.');
    }
    return dress(image, palette);
  }

  /// Replaces all colors in the [source] with the nearest colors
  /// from the [palette].
  Future<Image> dressFile(File source, UniPalette<int> palette) async =>
      dressBytes(await source.readAsBytes(), palette);
}
