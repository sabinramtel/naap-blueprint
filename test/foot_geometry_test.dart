import 'package:flutter_test/flutter_test.dart';
import 'package:naap/utils/foot_geometry.dart';

/// Turns paper cm into photo pixels with some perspective, the way a phone
/// held a little off straight would see it.
Pt toPhoto(double x, double y) {
  const h = [30.0, 4.0, 300.0, -2.0, 28.0, 250.0, 0.0006, 0.0011];
  final d = h[6] * x + h[7] * y + 1;
  return Pt((h[0] * x + h[1] * y + h[2]) / d, (h[3] * x + h[4] * y + h[5]) / d);
}

void main() {
  final corners = [toPhoto(0, 0), toPhoto(21, 0), toPhoto(21, 29.7), toPhoto(0, 29.7)];

  test('corners are put in order however they were tapped', () {
    final shuffled = [corners[2], corners[0], corners[3], corners[1]];
    final o = FootGeometry.orderCorners(shuffled);
    expect(o[0].x, closeTo(corners[0].x, 1e-9));
    expect(o[2].y, closeTo(corners[2].y, 1e-9));
  });

  test('a 25 cm foot measures 25 cm through perspective', () {
    final heel = toPhoto(10.5, 2);
    final toe = toPhoto(11, 27);
    // The true distance is sqrt(0.5^2 + 25^2) = 25.005 cm.
    expect(FootGeometry.footLengthCm(corners, heel, toe), closeTo(25.0, 0.05));
  });

  test('the tap order of the corners does not change the length', () {
    final heel = toPhoto(10.5, 3);
    final toe = toPhoto(10.5, 26);
    final a = FootGeometry.footLengthCm(corners, heel, toe);
    final b = FootGeometry.footLengthCm([corners[3], corners[1], corners[0], corners[2]], heel, toe);
    expect(a, closeTo(23.0, 0.05));
    expect(b, a);
  });

  test('paper touching the photo edge asks for a retake', () {
    final inside = FootGeometry.checkPaper(corners, width: 1200, height: 1600);
    expect(inside, PaperProblem.none);
    final cut = [const Pt(5, 300), ...corners.skip(1)];
    expect(FootGeometry.checkPaper(cut, width: 1200, height: 1600), PaperProblem.touchesEdge);
  });

  test('four points in a line are not a sheet of paper', () {
    final line = [const Pt(100, 100), const Pt(200, 200), const Pt(300, 300), const Pt(400, 400)];
    expect(FootGeometry.checkPaper(line, width: 1200, height: 1600), PaperProblem.badShape);
  });

  test('shoe sizes for a 26 cm foot', () {
    final s = FootGeometry.shoeSizes(26);
    expect(s.eu, 41);
    expect(s.uk, 7.5);
    expect(s.us, 8.5);
    expect(s.usWomen, 9.5);
    expect(FootGeometry.sizeText(s.eu), '41');
    expect(FootGeometry.sizeText(s.uk), '7.5');
  });

  test('a small foot gets children\'s sizes', () {
    final s = FootGeometry.shoeSizes(13);
    expect(s.isChild, isTrue);
    expect(s.eu, 22);
    expect(s.uk, 5);
    expect(s.us, 6);
    expect(s.usWomen, isNull);
  });

  test('no accepted foot length gives a size below 1', () {
    for (var mm = 100; mm <= 350; mm++) {
      final s = FootGeometry.shoeSizes(mm / 10);
      expect(s.uk, greaterThanOrEqualTo(1), reason: '$mm mm');
      expect(s.us, greaterThanOrEqualTo(1), reason: '$mm mm');
    }
  });

  test('foot lengths outside 10 to 35 cm are rejected', () {
    expect(FootGeometry.isFootLengthValid(24), isTrue);
    expect(FootGeometry.isFootLengthValid(5), isFalse);
    expect(FootGeometry.isFootLengthValid(40), isFalse);
  });
}
