import '../utils/size_recommender.dart';

/// One size in a brand's size chart (US-065, US-066): the largest body
/// measurement in cm that the size is made for. A missing value means the
/// brand doesn't give it.
class SizeChartRow {
  final String size;
  final double? chest;
  final double? waist;
  final double? hip;

  const SizeChartRow({required this.size, this.chest, this.waist, this.hip});

  /// The value for 'chest', 'waist' or 'hip'. A switch: O(1).
  double? valueOf(String area) => switch (area) {
        'chest' => chest,
        'waist' => waist,
        'hip' => hip,
        _ => null,
      };

  Map<String, dynamic> toJson() => {
        'size': size,
        if (chest != null) 'chest': chest,
        if (waist != null) 'waist': waist,
        if (hip != null) 'hip': hip,
      };

  factory SizeChartRow.fromJson(Map<String, dynamic> json) => SizeChartRow(
        size: json['size']?.toString() ?? '',
        chest: (json['chest'] as num?)?.toDouble(),
        waist: (json['waist'] as num?)?.toDouble(),
        hip: (json['hip'] as num?)?.toDouble(),
      );
}

/// A size chart for one kind of clothing from one shop (US-065), or NAAP's
/// standard chart when the shop hasn't uploaded one. Rows go from the
/// smallest size to the largest.
class BrandSizeChart {
  final List<SizeChartRow> rows;
  final DateTime updatedAt;

  /// True for NAAP's own chart, used when the shop has none.
  final bool isStandard;

  const BrandSizeChart({required this.rows, required this.updatedAt, this.isStandard = false});

  /// US-068 AC3: a chart more than a year old shows its date.
  bool isOld(DateTime now) => now.difference(updatedAt).inDays > 365;

  /// The row for a size, or null. A linear look through a handful of rows: O(sizes).
  SizeChartRow? row(String size) {
    for (final r in rows) {
      if (r.size == size) return r;
    }
    return null;
  }

  /// NAAP's standard charts, in cm of body measurement. They match the
  /// single-measurement charts in SizeRecommender, with the other areas
  /// filled in from common Nepali and Indian size tables.
  static BrandSizeChart standard(Garment garment) => BrandSizeChart(
        rows: _standard[garment]!,
        updatedAt: DateTime(2026, 12, 1),
        isStandard: true,
      );

  static const Map<Garment, List<SizeChartRow>> _standard = {
    Garment.top: [
      SizeChartRow(size: 'XS', chest: 84, waist: 70, hip: 88),
      SizeChartRow(size: 'S', chest: 90, waist: 76, hip: 94),
      SizeChartRow(size: 'M', chest: 98, waist: 84, hip: 100),
      SizeChartRow(size: 'L', chest: 106, waist: 92, hip: 106),
      SizeChartRow(size: 'XL', chest: 114, waist: 100, hip: 112),
      SizeChartRow(size: 'XXL', chest: 124, waist: 110, hip: 120),
    ],
    Garment.jeans: [
      SizeChartRow(size: '28', waist: 73, hip: 88),
      SizeChartRow(size: '30', waist: 78, hip: 93),
      SizeChartRow(size: '32', waist: 83, hip: 98),
      SizeChartRow(size: '34', waist: 88, hip: 103),
      SizeChartRow(size: '36', waist: 94, hip: 109),
      SizeChartRow(size: '38', waist: 100, hip: 115),
    ],
    Garment.dress: [
      SizeChartRow(size: 'XS', chest: 84, waist: 68, hip: 88),
      SizeChartRow(size: 'S', chest: 90, waist: 74, hip: 94),
      SizeChartRow(size: 'M', chest: 96, waist: 80, hip: 100),
      SizeChartRow(size: 'L', chest: 102, waist: 86, hip: 106),
      SizeChartRow(size: 'XL', chest: 110, waist: 94, hip: 114),
    ],
  };

  Map<String, dynamic> toJson() => {
        'rows': [for (final r in rows) r.toJson()],
        'updatedAt': updatedAt.millisecondsSinceEpoch,
      };

  factory BrandSizeChart.fromJson(Map<String, dynamic> json) => BrandSizeChart(
        rows: [
          for (final r in (json['rows'] as List?) ?? const [])
            if (r is Map) SizeChartRow.fromJson(Map<String, dynamic>.from(r)),
        ],
        updatedAt: DateTime.fromMillisecondsSinceEpoch((json['updatedAt'] as num?)?.toInt() ?? 0),
      );
}
