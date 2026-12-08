import 'measurements.dart';

/// One completed body scan kept in history (US-036).
///
/// [measurements] are the results produced by that scan.
/// [isCurrent] is true for the most recent scan only — derived at load time,
/// not stored, so it never goes stale.
class ScanRecord {
  final String id; // UUID, e.g. from DateTime.now().millisecondsSinceEpoch.toString()
  final DateTime scannedAt;
  final Measurements measurements;

  const ScanRecord({
    required this.id,
    required this.scannedAt,
    required this.measurements,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'scannedAt': scannedAt.millisecondsSinceEpoch,
    'measurements': measurements.toJson(),
  };

  factory ScanRecord.fromJson(Map<String, dynamic> json) => ScanRecord(
    id: json['id'] as String,
    scannedAt: DateTime.fromMillisecondsSinceEpoch(json['scannedAt'] as int),
    measurements: Measurements.fromJson(json['measurements'] as Map<String, dynamic>),
  );

  /// Returns the signed cm difference between [this] and [other] for each field.
  /// Positive = this record is larger.
  ScanDelta deltaFrom(ScanRecord other) => ScanDelta(
    chest: measurements.chest - other.measurements.chest,
    waist: measurements.waist - other.measurements.waist,
    hip: measurements.hip - other.measurements.hip,
    shoulder: measurements.shoulder - other.measurements.shoulder,
    inseam: measurements.inseam - other.measurements.inseam,
    sleeve: measurements.sleeve - other.measurements.sleeve,
  );
}

/// Signed centimetre change between two scans (US-036 AC3: show cm change).
class ScanDelta {
  final double chest;
  final double waist;
  final double hip;
  final double shoulder;
  final double inseam;
  final double sleeve;

  const ScanDelta({
    required this.chest,
    required this.waist,
    required this.hip,
    required this.shoulder,
    required this.inseam,
    required this.sleeve,
  });

  String format(double v) {
    if (v == 0) return '—';
    return '${v > 0 ? '+' : ''}${v.toStringAsFixed(1)} cm';
  }
}
