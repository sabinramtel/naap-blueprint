import '../models/measurements.dart';
import '../models/size_chart.dart';
import 'size_recommender.dart';

/// How one size fits one part of the body (US-064).
enum AreaFit { tight, snug, good, loose }

/// Where the body measurements came from (US-062 AC2, US-068 AC2).
enum SizeBasis { scan, typed, estimate }

/// How sure we are, said in words and never as a percentage (US-068 AC1).
enum SizeConfidence { strong, good, rough }

/// The fit of one size at one body area: how many cm of room are left.
class AreaResult {
  final String area; // 'chest', 'waist' or 'hip'
  final double bodyCm;
  final double sizeCm;
  final AreaFit fit;

  const AreaResult({required this.area, required this.bodyCm, required this.sizeCm, required this.fit});

  /// Room left in cm: negative means the size is smaller than the body.
  double get roomCm => sizeCm - bodyCm;
}

/// The size we recommend for one product (US-062, US-067, US-068).
class SizeAdviceResult {
  final String size;

  /// The next size down when the body sits right between two sizes
  /// (US-062 AC3). It is the tighter of the two.
  final String? tighterSize;
  final SizeBasis basis;
  final SizeConfidence confidence;
  final FitPreference fit;
  final List<AreaResult> areas;

  const SizeAdviceResult({
    required this.size,
    required this.tighterSize,
    required this.basis,
    required this.confidence,
    required this.fit,
    required this.areas,
  });

  bool get isBetweenSizes => tighterSize != null;
}

/// Compares body measurements with a size chart. No Flutter imports, so the
/// tests run as plain Dart. Every method is O(sizes x areas), and a chart
/// has at most a dozen sizes and three areas.
class FitMap {
  FitMap._();

  /// The body areas that matter for each kind of clothing, the first one
  /// being the one the size is chosen by.
  static const Map<Garment, List<String>> areasFor = {
    Garment.top: ['chest', 'waist'],
    Garment.jeans: ['waist', 'hip'],
    Garment.dress: ['hip', 'chest', 'waist'],
  };

  /// Room in cm the preferred fit asks for at the main area (US-067):
  /// slim is happy with a snug size, relaxed wants a looser one.
  static double targetRoom(FitPreference fit) => switch (fit) {
        FitPreference.slim => 0.0,
        FitPreference.regular => 1.0,
        FitPreference.relaxed => 4.0,
      };

  /// Words for the room left at one area (US-064 AC2).
  static AreaFit classify(double roomCm) {
    if (roomCm < 0) return AreaFit.tight;
    if (roomCm < 2) return AreaFit.snug;
    if (roomCm < 7) return AreaFit.good;
    return AreaFit.loose;
  }

  /// How [row] fits each area that the chart gives a value for (US-064 AC1).
  static List<AreaResult> areas(Garment garment, Measurements m, SizeChartRow row) {
    final out = <AreaResult>[];
    for (final area in areasFor[garment]!) {
      final sizeCm = row.valueOf(area);
      if (sizeCm == null) continue;
      final body = m.valueOf(area);
      out.add(AreaResult(area: area, bodyCm: body, sizeCm: sizeCm, fit: classify(sizeCm - body)));
    }
    return out;
  }

  static SizeBasis basisOf(Measurements m) {
    if (m.isSample) return SizeBasis.estimate;
    if (m.typed || m.edited.isNotEmpty) return SizeBasis.typed;
    return SizeBasis.scan;
  }

  /// Picks the size (US-062, US-067). Only sizes in [offered] are considered
  /// when it is given, so a shop's post only recommends sizes it sells.
  ///
  /// The size is the smallest one whose main area has at least the room the
  /// preferred fit asks for, with no other area tight. When the next size
  /// down is less than 2 cm short of that, both are named (AC3).
  static SizeAdviceResult? recommend({
    required Garment garment,
    required Measurements measurements,
    required BrandSizeChart chart,
    required FitPreference fit,
    List<String>? offered,
  }) {
    final keep = offered == null ? null : offered.toSet(); // O(1) checks below
    final rows = [
      for (final r in chart.rows)
        if (keep == null || keep.contains(r.size))
          if (r.valueOf(areasFor[garment]!.first) != null) r,
    ];
    if (rows.isEmpty) return null;
    final main = areasFor[garment]!.first;
    final body = measurements.valueOf(main);
    final target = targetRoom(fit);

    var chosen = rows.length - 1; // nothing big enough: the largest size
    for (var i = 0; i < rows.length; i++) {
      final room = rows[i].valueOf(main)! - body;
      final others = areas(garment, measurements, rows[i]);
      final anyTight = others.any((a) => a.fit == AreaFit.tight);
      if (room >= target && !anyTight) {
        chosen = i;
        break;
      }
    }

    String? tighter;
    if (chosen > 0) {
      final belowRoom = rows[chosen - 1].valueOf(main)! - body;
      if (belowRoom >= target - 2) tighter = rows[chosen - 1].size;
    }

    final results = areas(garment, measurements, rows[chosen]);
    final basis = basisOf(measurements);
    final mainRoom = rows[chosen].valueOf(main)! - body;
    final SizeConfidence confidence;
    if (basis == SizeBasis.estimate) {
      confidence = SizeConfidence.rough;
    } else if (basis == SizeBasis.scan &&
        tighter == null &&
        mainRoom >= target &&
        mainRoom < 7 &&
        !chart.isStandard) {
      confidence = SizeConfidence.strong;
    } else if (mainRoom < 0) {
      confidence = SizeConfidence.rough;
    } else {
      confidence = SizeConfidence.good;
    }

    return SizeAdviceResult(
      size: rows[chosen].size,
      tighterSize: tighter,
      basis: basis,
      confidence: confidence,
      fit: fit,
      areas: results,
    );
  }
}
