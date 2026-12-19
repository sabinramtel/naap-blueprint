import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../models/size_chart.dart';
import '../../services/unit_store.dart';
import '../../utils/length_units.dart';

/// US-066: a brand's size chart with chest, waist and hip for each size
/// (AC1), my size's row highlighted (AC2), sliding sideways when it is wider
/// than the screen (AC3), in cm or inches as I chose (AC4).
class SizeChartTable extends StatelessWidget {
  final BrandSizeChart chart;
  final String? highlight;
  final LengthUnit unit;

  const SizeChartTable({super.key, required this.chart, required this.highlight, required this.unit});

  static const List<String> _areas = ['chest', 'waist', 'hip'];

  @override
  Widget build(BuildContext context) {
    // Only the columns this chart gives: O(rows x 3).
    final shown = [for (final a in _areas) if (chart.rows.any((r) => r.valueOf(a) != null)) a];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingTextStyle: TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy),
        columns: [
          DataColumn(label: Text(AppStrings.size)),
          for (final a in shown) DataColumn(label: Text('${AppStrings.measureName(a)} (${LengthUnits.symbol(unit)})')),
        ],
        rows: [
          for (final r in chart.rows)
            DataRow(
              selected: r.size == highlight,
              color: WidgetStatePropertyAll(r.size == highlight ? AppColors.blueSoft : null),
              cells: [
                DataCell(Text(
                  r.size == highlight ? '${r.size}  ${AppStrings.yourSizeShort}' : r.size,
                  style: TextStyle(fontWeight: r.size == highlight ? FontWeight.w800 : FontWeight.w500),
                )),
                for (final a in shown)
                  DataCell(Text(r.valueOf(a) == null ? '-' : LengthUnits.number(r.valueOf(a)!, unit))),
              ],
            ),
        ],
      ),
    );
  }
}

/// Opens the chart in a sheet from the product page (US-066).
Future<void> showSizeChartSheet(BuildContext context, BrandSizeChart chart, {String? highlight}) async {
  await UnitStore.instance.load();
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: ValueListenableBuilder<LengthUnit>(
          valueListenable: UnitStore.instance.unit,
          builder: (context, unit, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppStrings.sizeChart, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.navy)),
              const SizedBox(height: 4),
              Text(
                chart.isStandard ? AppStrings.standardChartNote : AppStrings.shopChartNote,
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),
              SizeChartTable(chart: chart, highlight: highlight, unit: unit),
              const SizedBox(height: 8),
              Text(AppStrings.chartBodyNote, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ],
          ),
        ),
      ),
    ),
  );
}
