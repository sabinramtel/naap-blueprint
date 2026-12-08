import 'dart:math' as math;

/// The points on the body that the scan uses (US-028).
enum BodyPoint {
  nose,
  leftShoulder,
  rightShoulder,
  leftElbow,
  rightElbow,
  leftWrist,
  rightWrist,
  leftHip,
  rightHip,
  leftKnee,
  rightKnee,
  leftAnkle,
  rightAnkle,
  leftHeel,
  rightHeel,
}

/// One point found in a photo, in pixels, with how sure the detector is (0 to 1).
class LandmarkPoint {
  final double x;
  final double y;
  final double confidence;

  const LandmarkPoint(this.x, this.y, this.confidence);
}

/// Body points found in one photo or camera frame (US-028).
///
/// Points are in pixels of the upright image. [width] and [height] are that
/// image's size, used to place points on screen; they are 0 when unknown,
/// which is fine for measuring because measuring only compares distances.
class BodyLandmarks {
  final Map<BodyPoint, LandmarkPoint> points;
  final double width;
  final double height;

  const BodyLandmarks(this.points, {this.width = 0, this.height = 0});

  /// Points the detector is less sure about than this are ignored.
  static const double minConfidence = 0.5;

  LandmarkPoint? operator [](BodyPoint p) {
    final point = points[p];
    return point != null && point.confidence >= minConfidence ? point : null;
  }

  bool hasAll(Iterable<BodyPoint> wanted) => wanted.every((p) => this[p] != null);

  /// Straight-line distance in pixels, or null if either point is missing.
  double? distance(BodyPoint a, BodyPoint b) {
    final p = this[a];
    final q = this[b];
    if (p == null || q == null) return null;
    final dx = p.x - q.x;
    final dy = p.y - q.y;
    return math.sqrt(dx * dx + dy * dy);
  }

  /// Lowest point of the feet (largest y), using ankles and heels.
  double? get feetY {
    double? lowest;
    for (final p in const [BodyPoint.leftAnkle, BodyPoint.rightAnkle, BodyPoint.leftHeel, BodyPoint.rightHeel]) {
      final point = this[p];
      if (point != null && (lowest == null || point.y > lowest)) lowest = point.y;
    }
    return lowest;
  }
}
