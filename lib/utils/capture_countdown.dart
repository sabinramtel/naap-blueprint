import 'dart:async';

/// The 3-second countdown before the photo is taken by itself (US-031).
///
/// [onTick] gets the seconds left (3, 2, 1) and null when the countdown stops.
/// [onFinished] runs once when it reaches zero. Calling [cancel] (for example
/// when the person steps out of the outline) stops it without taking a photo.
class CaptureCountdown {
  CaptureCountdown({this.seconds = 3, required this.onTick, required this.onFinished});

  final int seconds;
  final void Function(int? secondsLeft) onTick;
  final void Function() onFinished;

  Timer? _timer;
  int? _left;

  int? get secondsLeft => _left;
  bool get isRunning => _left != null;

  void start() {
    if (isRunning) return;
    _left = seconds;
    onTick(_left);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }

  /// One second passed. Public so tests can drive it without waiting.
  void tick() {
    final left = _left;
    if (left == null) return;
    if (left <= 1) {
      _stop();
      onFinished();
    } else {
      _left = left - 1;
      onTick(_left);
    }
  }

  void cancel() {
    if (isRunning) _stop();
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
    _left = null;
    onTick(null);
  }
}
