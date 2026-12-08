import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:naap/utils/blur_check.dart';
import 'package:naap/utils/luma_frame.dart';

LumaFrame frame(int Function(int x, int y) value, {int size = 120}) {
  final bytes = Uint8List(size * size);
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      bytes[y * size + x] = value(x, y);
    }
  }
  return LumaFrame(bytes: bytes, width: size, height: size, rowStride: size);
}

void main() {
  test('sharp checkerboard is not blurry', () {
    expect(BlurCheck.isBlurry(frame((x, y) => ((x ~/ 3 + y ~/ 3) % 2) * 255)), isFalse);
  });

  test('smooth gradient is blurry', () {
    expect(BlurCheck.isBlurry(frame((x, y) => x * 2)), isTrue);
  });
}
