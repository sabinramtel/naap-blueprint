import 'package:flutter_test/flutter_test.dart';
import 'package:naap/utils/capture_countdown.dart';

void main() {
  test('counts 3, 2, 1 and takes the photo once', () {
    final ticks = <int?>[];
    var photos = 0;
    final c = CaptureCountdown(onTick: ticks.add, onFinished: () => photos++);
    c.start();
    c.tick();
    c.tick();
    c.tick();
    expect(ticks, [3, 2, 1, null]);
    expect(photos, 1);
    expect(c.isRunning, isFalse);
  });

  test('stepping out of the outline stops it without a photo', () {
    var photos = 0;
    final c = CaptureCountdown(onTick: (_) {}, onFinished: () => photos++);
    c.start();
    c.tick();
    c.cancel();
    c.tick();
    expect(photos, 0);
    expect(c.isRunning, isFalse);
  });

  test('starting twice does not restart the count', () {
    final ticks = <int?>[];
    final c = CaptureCountdown(onTick: ticks.add, onFinished: () {});
    c.start();
    c.tick();
    c.start();
    expect(ticks, [3, 2]);
    c.cancel();
  });
}
