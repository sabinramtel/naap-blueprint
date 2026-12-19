import '../models/size_chart.dart';
import 'size_recommender.dart';

/// What came out of reading a size chart (US-065).
class ChartReadResult {
  final List<SizeChartRow> rows;

  /// Column names the chart needs but doesn't have (AC2), for example ['chest'].
  final List<String> missingColumns;

  /// Line numbers, from 1, that couldn't be read and were left out.
  final List<int> skippedLines;

  const ChartReadResult({required this.rows, required this.missingColumns, required this.skippedLines});

  bool get isOk => missingColumns.isEmpty && rows.isNotEmpty;
}

/// Reads a size chart from a CSV file or from text read off a photo (US-065).
/// No Flutter imports, so the tests run as plain Dart. One pass over the
/// lines: O(lines x columns).
class SizeChartCsv {
  SizeChartCsv._();

  /// The columns a chart for this kind of clothing must have.
  static List<String> requiredColumns(Garment garment) => switch (garment) {
        Garment.top => const ['size', 'chest'],
        Garment.jeans => const ['size', 'waist'],
        Garment.dress => const ['size', 'hip'],
      };

  /// Other names shops use for the same columns.
  static const Map<String, String> _aliases = {
    'size': 'size',
    'sizes': 'size',
    'chest': 'chest',
    'bust': 'chest',
    'waist': 'waist',
    'hip': 'hip',
    'hips': 'hip',
    'seat': 'hip',
  };

  /// A CSV file: the first line names the columns, commas or semicolons
  /// between values.
  static ChartReadResult parseCsv(String text, Garment garment) =>
      _parse(text, garment, RegExp(r'[,;\t]'), assumeHeader: false);

  /// Text read off a photo of a printed chart (AC3). Values are split on
  /// spaces too. If no header line is found, the columns are taken to be in
  /// the usual order: size, then chest, waist and hip.
  static ChartReadResult parsePhotoText(String text, Garment garment) =>
      _parse(text, garment, RegExp(r'[,;\t ]+'), assumeHeader: true);

  static ChartReadResult _parse(String text, Garment garment, RegExp splitter, {required bool assumeHeader}) {
    final lines = text.split(RegExp(r'\r?\n'));
    List<String>? columns;
    var firstData = 0;
    for (var i = 0; i < lines.length; i++) {
      final cells = _cells(lines[i], splitter);
      if (cells.isEmpty) continue;
      final named = [for (final c in cells) _aliases[c.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '')]];
      if (named.contains('size')) {
        columns = [for (final n in named) n ?? ''];
        firstData = i + 1;
        break;
      }
      if (!assumeHeader) {
        columns = [for (final n in named) n ?? ''];
        firstData = i + 1;
        break;
      }
    }
    final cols = columns ?? (garment == Garment.jeans ? ['size', 'waist', 'hip'] : ['size', 'chest', 'waist', 'hip']);

    final missing = [for (final c in requiredColumns(garment)) if (!cols.contains(c)) c];
    if (missing.isNotEmpty) {
      return ChartReadResult(rows: const [], missingColumns: missing, skippedLines: const []);
    }

    final at = {for (var i = 0; i < cols.length; i++) if (cols[i].isNotEmpty) cols[i]: i};
    final rows = <SizeChartRow>[];
    final skipped = <int>[];
    for (var i = firstData; i < lines.length; i++) {
      final cells = _cells(lines[i], splitter);
      if (cells.isEmpty) continue;
      double? number(String column) {
        final index = at[column];
        if (index == null || index >= cells.length) return null;
        return double.tryParse(cells[index].replaceAll(RegExp(r'[^0-9.]'), ''));
      }

      final size = at['size']! < cells.length ? cells[at['size']!].trim() : '';
      final main = number(requiredColumns(garment)[1]);
      if (size.isEmpty || main == null || main < 30 || main > 200) {
        skipped.add(i + 1);
        continue;
      }
      rows.add(SizeChartRow(size: size, chest: number('chest'), waist: number('waist'), hip: number('hip')));
    }
    return ChartReadResult(rows: rows, missingColumns: const [], skippedLines: skipped);
  }

  static List<String> _cells(String line, RegExp splitter) =>
      [for (final c in line.trim().split(splitter)) if (c.trim().isNotEmpty) c.trim()];
}
