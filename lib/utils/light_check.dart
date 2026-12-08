import 'luma_frame.dart';

/// Is the room bright enough for a good scan photo? (US-032)
///
/// Averages the brightness of every [step]th pixel across and down, so a
/// 1080p frame costs about 30,000 reads: O(w·h / step²).
class LightCheck {
  LightCheck._();

  /// Average brightness (0 to 255) below this counts as too dark.
  static const double minAverage = 70;

  static double averageBrightness(LumaFrame f, {int step = 8}) {
    var n = 0;
    var sum = 0;
    for (var y = 0; y < f.height; y += step) {
      for (var x = 0; x < f.width; x += step) {
        sum += f.at(x, y);
        n++;
      }
    }
    return n == 0 ? 0 : sum / n;
  }

  static bool isBrightEnough(LumaFrame f) => averageBrightness(f) >= minAverage;
}
