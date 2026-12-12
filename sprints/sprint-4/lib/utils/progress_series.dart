import '../models/scan_record.dart';

/// One point on the progress chart (US-044).
class ProgressPoint {
  final DateTime date;
  final double cm;

  const ProgressPoint(this.date, this.cm);
}

/// The numbers behind the progress chart for one measurement (US-044).
///
/// Points run oldest to newest. x positions follow the scan dates, so a
/// long gap between scans shows as a long gap on the chart. All positions are
/// fractions from 0 to 1, so the painter only multiplies by its size.
/// Building is O(n log n) for the sort; every lookup after that is O(n).
class ProgressSeries {
  final List<ProgressPoint> points;

  ProgressSeries._(this.points);

  factory ProgressSeries.from(List<ScanRecord> scans, String key) {
    final sorted = [...scans]..sort((a, b) => a.scannedAt.compareTo(b.scannedAt));
    return ProgressSeries._([for (final s in sorted) ProgressPoint(s.scannedAt, s.measurements.valueOf(key))]);
  }

  /// A line needs two points. With one scan the screen asks for another.
  bool get canChart => points.length >= 2;

  /// Newest minus oldest, in cm. Positive means the measurement went up.
  double get change => points.isEmpty ? 0 : points.last.cm - points.first.cm;

  /// The value range on the y axis, with a little room above and below so the
  /// line never touches the edge. A flat line gets 1 cm each side.
  ({double low, double high}) get range {
    var low = points.first.cm;
    var high = points.first.cm;
    for (final p in points) {
      if (p.cm < low) low = p.cm;
      if (p.cm > high) high = p.cm;
    }
    final pad = high == low ? 1.0 : (high - low) * 0.15;
    return (low: low - pad, high: high + pad);
  }

  /// Where each point sits across the chart, from 0 (oldest) to 1 (newest).
  /// Scans on the same moment fall back to even spacing.
  List<double> get xs {
    if (points.length == 1) return [0.5];
    final start = points.first.date.millisecondsSinceEpoch;
    final span = points.last.date.millisecondsSinceEpoch - start;
    if (span == 0) return [for (var i = 0; i < points.length; i++) i / (points.length - 1)];
    return [for (final p in points) (p.date.millisecondsSinceEpoch - start) / span];
  }

  /// Height of a value on the chart, from 0 (bottom) to 1 (top).
  double yOf(double cm) {
    final r = range;
    return (cm - r.low) / (r.high - r.low);
  }

  /// The point closest to a tap, given the tap's x as a fraction of the width.
  int nearestIndex(double x) {
    final positions = xs;
    var best = 0;
    for (var i = 1; i < positions.length; i++) {
      if ((positions[i] - x).abs() < (positions[best] - x).abs()) best = i;
    }
    return best;
  }
}
