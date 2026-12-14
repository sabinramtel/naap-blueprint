import 'package:flutter_test/flutter_test.dart';
import 'package:naap/utils/foot_geometry.dart';
import 'package:naap/utils/garment_geometry.dart';

void main() {
  // An A4 sheet seen straight from above at 10 px per cm, long side across.
  const corners = [Pt(100, 100), Pt(397, 100), Pt(397, 310), Pt(100, 310)];

  test('a straight line across the floor is measured in cm', () {
    // 500 px at 10 px per cm is 50 cm.
    expect(GarmentGeometry.distanceCm(corners, const Pt(500, 400), const Pt(1000, 400)), closeTo(50, 0.1));
  });

  test('a diagonal is measured by its true length', () {
    // 300 by 400 px is 500 px, so 50 cm.
    expect(GarmentGeometry.distanceCm(corners, const Pt(500, 400), const Pt(800, 800)), closeTo(50, 0.1));
  });

  test('ranges catch taps that are clearly off', () {
    expect(GarmentGeometry.isValid(GarmentPart.chest, 52), isTrue);
    expect(GarmentGeometry.isValid(GarmentPart.chest, 5), isFalse);
    expect(GarmentGeometry.isValid(GarmentPart.length, 70), isTrue);
    expect(GarmentGeometry.isValid(GarmentPart.sleeve, 120), isFalse);
  });
}
