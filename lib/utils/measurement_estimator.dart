import 'dart:math' as math;

import '../models/body_landmarks.dart';
import '../models/measurements.dart';

/// Turns the body points from the front and side photos into measurements (US-028).
///
/// 1. Scale. The distance from nose to ankles is about 88% of standing height,
///    so the height saved in the profile gives centimetres per pixel. When both
///    photos show the full body, the two scales are averaged.
/// 2. Widths. Shoulder, chest, waist and hip widths come from the front photo.
///    Body points mark joints, not the body's edge, so each width is multiplied
///    by a factor from average body shapes.
/// 3. Round measurements. Chest, waist and hip are worked out as ellipses
///    (Ramanujan's formula), with the depth taken from average body ratios
///    until the side photo outline is added.
/// 4. Lengths. Inside leg runs from hip to ankle, sleeve from shoulder to wrist.
/// 5. Sense check. Each value is kept within 20% of what the person's height
///    suggests, so one badly placed point can't give a wild size.
///
/// If the front photo is missing the points it needs, the result is the
/// height-based sample, marked [Measurements.isSample] so screens label it
/// "Demo data". Everything here is a handful of sums: O(1).
class MeasurementEstimator {
  MeasurementEstimator._();

  static const double noseToAnkleShare = 0.88;
  static const double shoulderFactor = 1.12; // joint to joint, to seam to seam
  static const double chestFactor = 0.88; // shoulder joints to chest width
  static const double hipFactor = 1.9; // hip joints to hip width
  static const double waistFactor = 0.85; // between chest and hip width
  static const double chestDepth = 0.72; // depth as a share of width
  static const double waistDepth = 0.75;
  static const double hipDepth = 0.78;
  static const double inseamFactor = 0.92; // hip joint sits above the crotch
  static const double sleeveFactor = 1.07; // sleeve runs past the wrist joint
  static const double allowedDrift = 0.2;

  static const List<BodyPoint> frontNeeds = [
    BodyPoint.nose,
    BodyPoint.leftShoulder,
    BodyPoint.rightShoulder,
    BodyPoint.leftHip,
    BodyPoint.rightHip,
  ];

  static Measurements estimate({
    required BodyLandmarks? front,
    required BodyLandmarks? side,
    required int heightCm,
    DateTime? now,
  }) {
    final expected = Measurements.sample(heightCm, now: now);
    if (front == null || !front.hasAll(frontNeeds)) return expected;

    final scales = [_cmPerPixel(front, heightCm), if (side != null) _cmPerPixel(side, heightCm)].whereType<double>().toList();
    if (scales.isEmpty) return expected;
    final cm = scales.reduce((a, b) => a + b) / scales.length;

    final shoulderJoints = front.distance(BodyPoint.leftShoulder, BodyPoint.rightShoulder)! * cm;
    final hipJoints = front.distance(BodyPoint.leftHip, BodyPoint.rightHip)! * cm;
    final chestWidth = shoulderJoints * chestFactor;
    final hipWidth = hipJoints * hipFactor;
    final waistWidth = (chestWidth + hipWidth) / 2 * waistFactor;

    double keep(double value, double usual) =>
        _half(value.clamp(usual * (1 - allowedDrift), usual * (1 + allowedDrift)).toDouble());

    final inseam = _average([
      _length(front, [BodyPoint.leftHip, BodyPoint.leftKnee, BodyPoint.leftAnkle]),
      _length(front, [BodyPoint.rightHip, BodyPoint.rightKnee, BodyPoint.rightAnkle]),
    ]);
    final sleeve = _average([
      _length(front, [BodyPoint.leftShoulder, BodyPoint.leftElbow, BodyPoint.leftWrist]),
      _length(front, [BodyPoint.rightShoulder, BodyPoint.rightElbow, BodyPoint.rightWrist]),
    ]);

    return Measurements(
      chest: keep(ellipse(chestWidth, chestWidth * chestDepth), expected.chest),
      waist: keep(ellipse(waistWidth, waistWidth * waistDepth), expected.waist),
      hip: keep(ellipse(hipWidth, hipWidth * hipDepth), expected.hip),
      shoulder: keep(shoulderJoints * shoulderFactor, expected.shoulder),
      inseam: inseam == null ? expected.inseam : keep(inseam * cm * inseamFactor, expected.inseam),
      sleeve: sleeve == null ? expected.sleeve : keep(sleeve * cm * sleeveFactor, expected.sleeve),
      takenAt: now ?? DateTime.now(),
    );
  }

  /// Perimeter of an ellipse [width] wide and [depth] deep (Ramanujan).
  static double ellipse(double width, double depth) {
    final a = width / 2;
    final b = depth / 2;
    return math.pi * (3 * (a + b) - math.sqrt((3 * a + b) * (a + 3 * b)));
  }

  static double? _cmPerPixel(BodyLandmarks body, int heightCm) {
    final nose = body[BodyPoint.nose];
    final feet = body.feetY;
    if (nose == null || feet == null || feet <= nose.y) return null;
    return heightCm * noseToAnkleShare / (feet - nose.y);
  }

  /// Length in pixels along a chain of points, or null if one is missing.
  static double? _length(BodyLandmarks body, List<BodyPoint> chain) {
    var total = 0.0;
    for (var i = 1; i < chain.length; i++) {
      final d = body.distance(chain[i - 1], chain[i]);
      if (d == null) return null;
      total += d;
    }
    return total;
  }

  static double? _average(List<double?> values) {
    final found = values.whereType<double>().toList();
    if (found.isEmpty) return null;
    return found.reduce((a, b) => a + b) / found.length;
  }

  static double _half(double v) => (v * 2).roundToDouble() / 2;
}
