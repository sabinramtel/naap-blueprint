import 'dart:math' as math;

import 'foot_geometry.dart';

/// What the garment scan measures (US-049).
enum GarmentPart { chest, length, sleeve }

/// US-049: measures a garment laid flat next to an A4 sheet.
///
/// The four paper corners give a perspective map from photo pixels to
/// centimetres on the floor (the same maths as the shoe size scan). Each
/// measurement is then two taps: its two ends, mapped onto the floor and
/// measured. Everything is constant work: O(1).
class GarmentGeometry {
  GarmentGeometry._();

  /// Sensible ranges for a flat garment, in cm. Anything outside means a tap was off.
  static const Map<GarmentPart, (double, double)> ranges = {
    GarmentPart.chest: (20, 90), // flat across, so half the round chest
    GarmentPart.length: (25, 170),
    GarmentPart.sleeve: (5, 90),
  };

  /// Distance in cm between two tapped points on the floor, to the nearest mm.
  static double distanceCm(List<Pt> corners, Pt a, Pt b) {
    final h = FootGeometry.paperMap(corners);
    final p = FootGeometry.apply(h, a);
    final q = FootGeometry.apply(h, b);
    final cm = math.sqrt(math.pow(p.x - q.x, 2) + math.pow(p.y - q.y, 2));
    return (cm * 10).roundToDouble() / 10;
  }

  static bool isValid(GarmentPart part, double cm) {
    final (low, high) = ranges[part]!;
    return cm >= low && cm <= high;
  }
}
