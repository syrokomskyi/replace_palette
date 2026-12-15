import 'package:image/image.dart';
import 'package:test/test.dart';

const testGoldenPath = './test/data/goldens';

void testImageEquals(Image a, Image b) {
  expect(b.width, equals(a.width));
  expect(b.height, equals(a.height));
  expect(b.format, equals(a.format));
  expect(b.numChannels, equals(a.numChannels));
  expect(b.numFrames, equals(a.numFrames));
  expect(b.hasPalette, equals(a.hasPalette));
  final c = a.iterator..moveNext();
  for (final pb in b) {
    final pa = c.current;
    expect(pb, equals(pa));
    c.moveNext();
  }
}
