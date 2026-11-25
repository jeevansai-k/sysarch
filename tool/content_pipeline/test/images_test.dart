import 'dart:convert';
import 'dart:typed_data';

import 'package:content_pipeline/src/images.dart';
import 'package:test/test.dart';

void main() {
  test('decodeCamo recovers the original URL', () {
    const hex = '687474703a2f2f692e696d6775722e636f6d2f6b307431652e706e67';
    expect(decodeCamo(hex), 'http://i.imgur.com/k0t1e.png');
    expect(decodeCamo('zz'), isNull);
  });

  test('readImageSize reads PNG headers', () {
    final b = Uint8List(32);
    b.setAll(0, [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
    ByteData.sublistView(b)
      ..setUint32(16, 1234)
      ..setUint32(20, 567);
    expect(readImageSize(b), (1234, 567));
  });

  test('averageColorFromPpm', () {
    final header = ascii.encode('P6\n2 1\n255\n');
    final ppm = Uint8List.fromList([...header, 255, 0, 0, 0, 0, 255]);
    expect(averageColorFromPpm(ppm), '#7F007F');
  });
}
