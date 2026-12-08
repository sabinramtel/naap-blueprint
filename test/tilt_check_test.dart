import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:naap/utils/tilt_check.dart';

void main() {
  test('upright phone is 0 degrees', () => expect(TiltCheck.tiltDegrees(0, 9.81, 0), closeTo(0, 0.01)));

  test('8 degrees passes, 12 degrees fails', () {
    double tilted(double deg) => TiltCheck.tiltDegrees(9.81 * math.sin(deg * math.pi / 180), 9.81 * math.cos(deg * math.pi / 180), 0);
    expect(tilted(8), closeTo(8, 0.01));
    expect(TiltCheck.isUpright(9.81 * math.sin(8 * math.pi / 180), 9.81 * math.cos(8 * math.pi / 180), 0), isTrue);
    expect(TiltCheck.isUpright(9.81 * math.sin(12 * math.pi / 180), 9.81 * math.cos(12 * math.pi / 180), 0), isFalse);
  });

  test('phone lying flat is not upright', () => expect(TiltCheck.isUpright(0, 0, 9.81), isFalse));
}
