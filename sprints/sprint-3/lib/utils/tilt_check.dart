import 'dart:math' as math;

/// Is the phone held upright? (US-032)
///
/// Held upright in portrait, gravity pulls straight down the phone's long
/// side (the y axis). The tilt is the angle between that side and gravity,
/// from the accelerometer reading x, y, z in m/s². Leaning left, right,
/// forward or back all count.
class TiltCheck {
  TiltCheck._();

  static const double maxDegrees = 10;

  static double tiltDegrees(double x, double y, double z) {
    final g = math.sqrt(x * x + y * y + z * z);
    if (g == 0) return 90;
    final cos = (y.abs() / g).clamp(0.0, 1.0);
    return math.acos(cos) * 180 / math.pi;
  }

  static bool isUpright(double x, double y, double z) => tiltDegrees(x, y, z) <= maxDegrees;
}
