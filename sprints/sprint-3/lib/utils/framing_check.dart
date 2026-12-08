import '../models/body_landmarks.dart';

/// Which photo the camera is taking (US-028, US-030).
enum ScanView { front, side }

/// What the person should do to stand inside the outline (US-030).
enum FramingHint { none, noBody, stepBack, moveCloser, moveIntoOutline }

class FramingResult {
  final bool inside;
  final FramingHint hint;

  const FramingResult(this.inside, this.hint);

  static const noBody = FramingResult(false, FramingHint.noBody);
}

/// Decides whether the whole body is inside the outline on the camera screen (US-030).
///
/// The outline fills the box between [left], [right], [top] and [bottom], as
/// shares of the screen; BodyOutlineOverlay draws the same box. The head and
/// feet must be inside it, the body must fill at least [minFill] of its
/// height, and the shoulders and hips must sit between its sides.
class FramingCheck {
  FramingCheck._();

  static const double left = 0.18;
  static const double right = 0.82;
  static const double top = 0.06;
  static const double bottom = 0.95;
  static const double minFill = 0.6;

  static FramingResult evaluate(BodyLandmarks? body, ScanView view) {
    if (body == null || body.width <= 0 || body.height <= 0) return FramingResult.noBody;
    final nose = body[BodyPoint.nose];
    final feet = body.feetY;
    if (nose == null) return FramingResult.noBody;
    // AC3: no feet in the picture means the person is too close.
    if (feet == null) return const FramingResult(false, FramingHint.stepBack);

    final headY = nose.y / body.height;
    final feetY = feet / body.height;
    if (headY < top || feetY > bottom) return const FramingResult(false, FramingHint.stepBack);
    if (feetY - headY < minFill) return const FramingResult(false, FramingHint.moveCloser);

    // Side view: one side of the body may be hidden, so any found point counts.
    const torso = [BodyPoint.nose, BodyPoint.leftShoulder, BodyPoint.rightShoulder, BodyPoint.leftHip, BodyPoint.rightHip];
    for (final p in torso) {
      final point = body[p];
      if (point == null) {
        if (view == ScanView.front && p != BodyPoint.nose) return const FramingResult(false, FramingHint.moveIntoOutline);
        continue;
      }
      final x = point.x / body.width;
      if (x < left || x > right) return const FramingResult(false, FramingHint.moveIntoOutline);
    }
    return const FramingResult(true, FramingHint.none);
  }
}
