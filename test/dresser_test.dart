// ignore_for_file: avoid_print

import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' hide Palette;
import 'package:replace_palette/replace_palette.dart';
import 'package:test/test.dart';
import 'package:uni_color_model/uni_color_model.dart';

import 'utils.dart';

void main() async {
  group('Dresser - contracts', () {
    const dresser = Dresser();

    test('replaces colors with the nearest palette colors', () async {
      final image = Image(width: 2, height: 1, numChannels: 3)
        ..setPixelRgb(0, 0, 250, 10, 10)
        ..setPixelRgb(1, 0, 10, 250, 10);
      final palette = UniPalette<int>.iterableInt(const [
        0xffff0000,
        0xff00ff00,
      ], ColorModel.rgb);

      final result = await dresser.dress(image, palette);

      expect(identical(result, image), isTrue);
      expect(result.getPixel(0, 0).r, equals(0xff));
      expect(result.getPixel(0, 0).g, equals(0));
      expect(result.getPixel(0, 0).b, equals(0));
      expect(result.getPixel(1, 0).r, equals(0));
      expect(result.getPixel(1, 0).g, equals(0xff));
      expect(result.getPixel(1, 0).b, equals(0));
    });

    test('preserves alpha while replacing RGB channels', () async {
      final image = Image(width: 1, height: 1, numChannels: 4)
        ..setPixelRgba(0, 0, 250, 10, 10, 37);
      final palette = UniPalette<int>.iterableInt(const [
        0xffff0000,
        0xff00ff00,
      ], ColorModel.rgb);

      final result = await dresser.dress(image, palette);
      final pixel = result.getPixel(0, 0);

      expect(pixel.r, equals(0xff));
      expect(pixel.g, equals(0));
      expect(pixel.b, equals(0));
      expect(pixel.a, equals(37));
    });

    test(
      'recolors indexed palette entries without corrupting indices',
      () async {
        final indexedPalette = PaletteUint8(2, 3)
          ..setRgb(0, 250, 10, 10)
          ..setRgb(1, 10, 250, 10);
        final image =
            Image(width: 2, height: 1, numChannels: 3, palette: indexedPalette)
              ..setPixelIndex(0, 0, 0)
              ..setPixelIndex(1, 0, 1);
        final palette = UniPalette<int>.iterableInt(const [
          0xffff0000,
          0xff00ff00,
        ], ColorModel.rgb);

        final result = await dresser.dress(image, palette);

        expect(result.getPixelIndex(0, 0), equals(0));
        expect(result.getPixelIndex(1, 0), equals(1));
        expect(indexedPalette.getRed(0), equals(0xff));
        expect(indexedPalette.getGreen(0), equals(0));
        expect(indexedPalette.getBlue(0), equals(0));
        expect(indexedPalette.getRed(1), equals(0));
        expect(indexedPalette.getGreen(1), equals(0xff));
        expect(indexedPalette.getBlue(1), equals(0));
      },
    );

    test('dresses every frame of an animated image', () async {
      final image = Image(width: 1, height: 1, numChannels: 3)
        ..setPixelRgb(0, 0, 10, 10, 10);
      final secondFrame = Image(width: 1, height: 1, numChannels: 3)
        ..setPixelRgb(0, 0, 250, 250, 250);
      image.addFrame(secondFrame);
      final palette = UniPalette<int>.iterableInt(const [
        0xff000000,
        0xffffffff,
      ], ColorModel.rgb);

      final result = await dresser.dress(image, palette);

      expect(result.numFrames, equals(2));
      expect(result.frames[0].getPixel(0, 0).r, equals(0));
      expect(result.frames[1].getPixel(0, 0).r, equals(0xff));
    });

    test('promotes grayscale images before applying an RGB palette', () async {
      final image = Image(width: 1, height: 1, numChannels: 1)
        ..setPixelR(0, 0, 250);
      final palette = UniPalette<int>.iterableInt(const [
        0xff000000,
        0xffffffff,
      ], ColorModel.rgb);

      final result = await dresser.dress(image, palette);
      final pixel = result.getPixel(0, 0);

      expect(result.numChannels, greaterThanOrEqualTo(3));
      expect(pixel.r, equals(0xff));
      expect(pixel.g, equals(0xff));
      expect(pixel.b, equals(0xff));
    });

    test(
      'scales non-8-bit image channels instead of truncating them',
      () async {
        final image =
            Image(width: 2, height: 1, format: Format.uint16, numChannels: 3)
              ..setPixelRgb(0, 0, 1000, 1000, 1000)
              ..setPixelRgb(1, 0, 40000, 40000, 40000);
        final palette = UniPalette<int>.iterableInt(const [
          0xff000000,
          0xffffffff,
        ], ColorModel.rgb);

        final result = await dresser.dress(image, palette);
        final darkPixel = result.getPixel(0, 0);
        final lightPixel = result.getPixel(1, 0);

        expect(darkPixel.r, lessThan(100));
        expect(darkPixel.g, lessThan(100));
        expect(darkPixel.b, lessThan(100));
        expect(lightPixel.r, greaterThan(60000));
        expect(lightPixel.g, greaterThan(60000));
        expect(lightPixel.b, greaterThan(60000));
      },
    );

    test('throws FormatException for undecodable bytes', () async {
      final palette = UniPalette<int>.iterableInt(const [
        0xff000000,
        0xffffffff,
      ], ColorModel.rgb);

      await expectLater(
        dresser.dressBytes(Uint8List.fromList(const [0, 1, 2, 3]), palette),
        throwsFormatException,
      );
    });
  });

  group('Dresser - some real palettes', () {
    const dresser = Dresser();
    // load palettes, sources:
    //   - https://github.com/ivstiv/pixelart-converter/tree/master/src/main/resources/palettes

    Future<void> dress(String filePalette) async {
      const fileSource = 'colorful_swirl';
      final palette = UniPalette<int>.file(
        'test/data/palettes/$filePalette.json',
        ColorModel.rgb,
      );
      final image = await dresser.dressFile(
        File('test/data/$fileSource.webp'),
        palette,
      );
      final expected = decodePng(
        File('$testGoldenPath/${fileSource}_$filePalette.png')
            .readAsBytesSync(),
      )!;
      testImageEquals(expected, image);
    }

    test('dress all', timeout: const Timeout.factor(4), () async {
      const filesPalettes = [
        'black_rgb_white',
        'black_white',
        'faber_castell_36',
        'grey_0_8',
        'grey_0_128',
        'grey_0_256',
        'sepia',
      ];
      for (final fp in filesPalettes) {
        print('Dressing `$fp`...');
        await dress(fp);
      }
    });
  });
}
