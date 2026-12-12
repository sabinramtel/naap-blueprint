import 'package:flutter_test/flutter_test.dart';
import 'package:naap/models/measurements.dart';
import 'package:naap/models/scan_record.dart';
import 'package:naap/utils/progress_series.dart';

ScanRecord scan(String id, DateTime when, double waist) => ScanRecord(
      id: id,
      scannedAt: when,
      measurements: Measurements(
          chest: 95, waist: waist, hip: 98, shoulder: 45, inseam: 78, sleeve: 60, takenAt: when),
    );

void main() {
  final jan = DateTime(2026, 1, 1);
  final feb = DateTime(2026, 2, 1);
  final apr = DateTime(2026, 4, 1);

  test('points run oldest first even when history is newest first', () {
    final s = ProgressSeries.from([scan('c', apr, 80), scan('a', jan, 86), scan('b', feb, 84)], 'waist');
    expect([for (final p in s.points) p.cm], [86, 84, 80]);
    expect(s.change, -6);
  });

  test('one scan cannot draw a line', () {
    expect(ProgressSeries.from([scan('a', jan, 86)], 'waist').canChart, isFalse);
    expect(ProgressSeries.from([scan('a', jan, 86), scan('b', feb, 84)], 'waist').canChart, isTrue);
  });

  test('x follows the dates and y stays inside the chart', () {
    final s = ProgressSeries.from([scan('a', jan, 86), scan('b', feb, 84), scan('c', apr, 80)], 'waist');
    final xs = s.xs;
    expect(xs.first, 0);
    expect(xs.last, 1);
    expect(xs[1], closeTo(31 / 90, 0.01));
    for (final p in s.points) {
      expect(s.yOf(p.cm), greaterThan(0));
      expect(s.yOf(p.cm), lessThan(1));
    }
  });

  test('a tap picks the nearest point', () {
    final s = ProgressSeries.from([scan('a', jan, 86), scan('b', feb, 84), scan('c', apr, 80)], 'waist');
    expect(s.nearestIndex(0.05), 0);
    expect(s.nearestIndex(0.4), 1);
    expect(s.nearestIndex(0.9), 2);
  });

  test('a flat line still has room above and below', () {
    final s = ProgressSeries.from([scan('a', jan, 80), scan('b', feb, 80)], 'waist');
    expect(s.range.low, 79);
    expect(s.range.high, 81);
    expect(s.yOf(80), 0.5);
  });
}
