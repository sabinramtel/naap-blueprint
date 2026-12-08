import 'package:flutter_test/flutter_test.dart';
import 'package:naap/models/body_landmarks.dart';
import 'package:naap/utils/measurement_estimator.dart';

/// A front photo of someone 170 cm tall, 1000 px from nose to ankles.
BodyLandmarks frontPhoto({double shoulderPx = 230, double hipPx = 110}) {
  const cx = 500.0;
  LandmarkPoint p(double x, double y) => LandmarkPoint(x, y, 0.95);
  return BodyLandmarks({
    BodyPoint.nose: p(cx, 100),
    BodyPoint.leftShoulder: p(cx - shoulderPx / 2, 250),
    BodyPoint.rightShoulder: p(cx + shoulderPx / 2, 250),
    BodyPoint.leftElbow: p(cx - 150, 450),
    BodyPoint.rightElbow: p(cx + 150, 450),
    BodyPoint.leftWrist: p(cx - 160, 630),
    BodyPoint.rightWrist: p(cx + 160, 630),
    BodyPoint.leftHip: p(cx - hipPx / 2, 580),
    BodyPoint.rightHip: p(cx + hipPx / 2, 580),
    BodyPoint.leftKnee: p(cx - 60, 850),
    BodyPoint.rightKnee: p(cx + 60, 850),
    BodyPoint.leftAnkle: p(cx - 55, 1100),
    BodyPoint.rightAnkle: p(cx + 55, 1100),
  });
}

void main() {
  test('missing photo gives height-based demo values', () {
    final m = MeasurementEstimator.estimate(front: null, side: null, heightCm: 170);
    expect(m.isSample, isTrue);
  });

  test('full front photo gives measured values, not demo', () {
    final m = MeasurementEstimator.estimate(front: frontPhoto(), side: null, heightCm: 170);
    expect(m.isSample, isFalse);
    // 170 cm * 0.88 / 1000 px = 0.1496 cm per px; 230 px shoulders = 34.4 cm joints, x1.12 = 38.5
    expect(m.shoulder, 38.5);
  });

  test('values stay within 20% of what height suggests', () {
    final wild = MeasurementEstimator.estimate(front: frontPhoto(shoulderPx: 900, hipPx: 900), side: null, heightCm: 170);
    final usual = MeasurementEstimator.estimate(front: null, side: null, heightCm: 170);
    expect(wild.chest, lessThanOrEqualTo(usual.chest * 1.2 + 0.5));
    expect(wild.hip, lessThanOrEqualTo(usual.hip * 1.2 + 0.5));
  });

  test('wider body in the photo gives a bigger chest', () {
    final slim = MeasurementEstimator.estimate(front: frontPhoto(shoulderPx: 210), side: null, heightCm: 170);
    final broad = MeasurementEstimator.estimate(front: frontPhoto(shoulderPx: 250), side: null, heightCm: 170);
    expect(broad.chest, greaterThan(slim.chest));
  });

  test('ellipse of equal sides is a circle', () {
    expect(MeasurementEstimator.ellipse(10, 10), closeTo(31.416, 0.01));
  });

  test('results are rounded to the nearest half centimetre', () {
    final m = MeasurementEstimator.estimate(front: frontPhoto(), side: null, heightCm: 170);
    for (final v in [m.chest, m.waist, m.hip, m.shoulder, m.inseam, m.sleeve]) {
      expect((v * 2) % 1, 0);
    }
  });
}
