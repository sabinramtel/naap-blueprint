import 'package:flutter_test/flutter_test.dart';
import 'package:naap/utils/size_chart_csv.dart';
import 'package:naap/utils/size_recommender.dart';

void main() {
  test('a good CSV becomes one row per size', () {
    const csv = 'Size,Chest,Waist,Hip\nS,90,76,94\nM,98,84,100\nL,106,92,106\n';
    final r = SizeChartCsv.parseCsv(csv, Garment.top);
    expect(r.isOk, isTrue);
    expect(r.rows.map((x) => x.size), ['S', 'M', 'L']);
    expect(r.rows[1].chest, 98);
    expect(r.rows[1].hip, 100);
  });

  test('a missing column is named', () {
    const csv = 'Size,Waist,Hip\nS,76,94\n';
    final r = SizeChartCsv.parseCsv(csv, Garment.top);
    expect(r.isOk, isFalse);
    expect(r.missingColumns, ['chest']);
  });

  test('other names for a column are understood', () {
    const csv = 'size;bust;waist\nM;96;80\n';
    final r = SizeChartCsv.parseCsv(csv, Garment.top);
    expect(r.rows.single.chest, 96);
  });

  test('lines that are not sizes are left out and counted', () {
    const csv = 'Size,Chest\nS,90\nnotes,see label\nM,98\n';
    final r = SizeChartCsv.parseCsv(csv, Garment.top);
    expect(r.rows.length, 2);
    expect(r.skippedLines, [3]);
  });

  test('text from a photo with spaces is read in the usual order', () {
    const text = 'S 90 76 94\nM 98 84 100\n';
    final r = SizeChartCsv.parsePhotoText(text, Garment.top);
    expect(r.rows.map((x) => x.size), ['S', 'M']);
    expect(r.rows[0].waist, 76);
  });
}
