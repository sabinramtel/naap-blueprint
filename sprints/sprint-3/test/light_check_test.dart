import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:naap/utils/light_check.dart';
import 'package:naap/utils/luma_frame.dart';

LumaFrame flat(int value, {int pixelStride = 1, int offset = 0}) {
  const w = 64, h = 64;
  final bytes = Uint8List(w * h * pixelStride)..fillRange(0, w * h * pixelStride, value);
  return LumaFrame(bytes: bytes, width: w, height: h, rowStride: w * pixelStride, pixelStride: pixelStride, offset: offset);
}

void main() {
  test('dark room fails', () => expect(LightCheck.isBrightEnough(flat(30)), isFalse));
  test('bright room passes', () => expect(LightCheck.isBrightEnough(flat(140)), isTrue));
  test('iPhone BGRA frames read the green byte', () {
    expect(LightCheck.averageBrightness(flat(120, pixelStride: 4, offset: 1)), 120);
  });
}
