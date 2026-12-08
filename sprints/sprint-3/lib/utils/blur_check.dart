import 'luma_frame.dart';

/// Tells a sharp photo from a blurry one (US-028 capture, used by the
/// photo preview from US-033).
///
/// A sharp photo has strong edges, so the Laplacian (each pixel compared with
/// its four neighbours) varies a lot. A blurry photo has soft edges and a low
/// variance. Only every [step]th pixel is read, so a 1080p frame costs about
/// 130,000 reads: O(w·h / step²), with no extra memory.
class BlurCheck {
  BlurCheck._();

  /// Below this the photo counts as blurry. Tuned on phone frames of people
  /// standing 2 to 3 metres away.
  static const double threshold = 40;

  static double sharpness(LumaFrame f, {int step = 3}) {
    var n = 0;
    var sum = 0.0;
    var sumSq = 0.0;
    for (var y = step; y < f.height - step; y += step) {
      for (var x = step; x < f.width - step; x += step) {
        final lap = 4 * f.at(x, y) - f.at(x - step, y) - f.at(x + step, y) - f.at(x, y - step) - f.at(x, y + step);
        sum += lap;
        sumSq += lap * lap;
        n++;
      }
    }
    if (n == 0) return 0;
    final mean = sum / n;
    return sumSq / n - mean * mean;
  }

  static bool isBlurry(LumaFrame f) => sharpness(f) < threshold;
}
