import 'package:flutter_test/flutter_test.dart';
import 'package:naap/models/measurements.dart';
import 'package:naap/models/size_chart.dart';
import 'package:naap/utils/fit_map.dart';
import 'package:naap/utils/size_recommender.dart';

Measurements body({double chest = 95, double waist = 80, double hip = 97, bool typed = false, bool sample = false}) =>
    Measurements(
      chest: chest,
      waist: waist,
      hip: hip,
      shoulder: 44,
      inseam: 78,
      sleeve: 60,
      takenAt: DateTime(2026, 12, 1),
      typed: typed,
      isSample: sample,
    );

void main() {
  final tops = BrandSizeChart.standard(Garment.top);

  test('room left decides the fit words', () {
    expect(FitMap.classify(-1), AreaFit.tight);
    expect(FitMap.classify(1), AreaFit.snug);
    expect(FitMap.classify(4), AreaFit.good);
    expect(FitMap.classify(9), AreaFit.loose);
  });

  test('a 95 cm chest gets M on the standard top chart', () {
    final r = FitMap.recommend(garment: Garment.top, measurements: body(), chart: tops, fit: FitPreference.regular)!;
    expect(r.size, 'M');
    expect(r.areas.map((a) => a.area), ['chest', 'waist']);
  });

  test('a relaxed fit goes up a size near the boundary', () {
    final regular = FitMap.recommend(
        garment: Garment.top, measurements: body(chest: 96), chart: tops, fit: FitPreference.regular)!;
    final relaxed = FitMap.recommend(
        garment: Garment.top, measurements: body(chest: 96), chart: tops, fit: FitPreference.relaxed)!;
    expect(regular.size, 'M');
    expect(relaxed.size, 'L');
  });

  test('a body just over a size names both sizes, the smaller one tighter', () {
    final r = FitMap.recommend(
        garment: Garment.top, measurements: body(chest: 90.5), chart: tops, fit: FitPreference.regular)!;
    expect(r.size, 'M');
    expect(r.tighterSize, 'S');
    expect(r.isBetweenSizes, isTrue);
  });

  test('only sizes the shop sells are recommended', () {
    final r = FitMap.recommend(
      garment: Garment.top,
      measurements: body(),
      chart: tops,
      fit: FitPreference.regular,
      offered: const ['L', 'XL'],
    )!;
    expect(r.size, 'L');
  });

  test('typed values and height estimates are named and lower the confidence', () {
    final typed = FitMap.recommend(
        garment: Garment.top, measurements: body(typed: true), chart: tops, fit: FitPreference.regular)!;
    final sample = FitMap.recommend(
        garment: Garment.top, measurements: body(sample: true), chart: tops, fit: FitPreference.regular)!;
    expect(typed.basis, SizeBasis.typed);
    expect(sample.basis, SizeBasis.estimate);
    expect(sample.confidence, SizeConfidence.rough);
  });

  test('a shop chart and a scan inside the size give a strong match', () {
    final shopChart = BrandSizeChart(
      rows: const [
        SizeChartRow(size: 'M', chest: 99, waist: 86),
        SizeChartRow(size: 'L', chest: 106, waist: 94),
      ],
      updatedAt: DateTime(2026, 11, 1),
    );
    final r = FitMap.recommend(garment: Garment.top, measurements: body(), chart: shopChart, fit: FitPreference.regular)!;
    expect(r.size, 'M');
    expect(r.confidence, SizeConfidence.strong);
  });

  test('a chart older than a year is flagged', () {
    final old = BrandSizeChart(rows: const [], updatedAt: DateTime(2025, 1, 1));
    expect(old.isOld(DateTime(2026, 12, 20)), isTrue);
    expect(tops.isOld(DateTime(2026, 12, 20)), isFalse);
  });
}
