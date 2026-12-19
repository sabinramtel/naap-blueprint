import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../models/size_chart.dart';
import '../../services/unit_store.dart';
import '../../utils/fit_labels.dart';
import '../../utils/fit_map.dart';
import '../../utils/length_units.dart';

/// Words for where the measurements came from (US-062 AC2, US-068 AC2).
String basisText(SizeBasis basis) => switch (basis) {
      SizeBasis.scan => AppStrings.basisScan,
      SizeBasis.typed => AppStrings.basisTyped,
      SizeBasis.estimate => AppStrings.basisEstimate,
    };

/// How sure we are, in words and never as a percentage (US-068 AC1).
String confidenceText(SizeConfidence c) => switch (c) {
      SizeConfidence.strong => AppStrings.strongMatch,
      SizeConfidence.good => AppStrings.goodMatch,
      SizeConfidence.rough => AppStrings.roughGuide,
    };

/// US-068 AC4: "How we chose this size" lists the measurements that were
/// used, where they came from, the fit I like and the chart they were
/// compared with.
Future<void> showSizeReasonSheet(BuildContext context, SizeAdviceResult advice, BrandSizeChart chart) async {
  await UnitStore.instance.load();
  if (!context.mounted) return;
  final unit = UnitStore.instance.unit.value;
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        children: [
          Text(AppStrings.howWeChose, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.navy)),
          const SizedBox(height: 10),
          Text(AppStrings.measurementsUsed, style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy)),
          for (final a in advice.areas)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(AppStrings.measureName(a.area)),
              trailing: Text(
                '${LengthUnits.format(a.bodyCm, unit)}  ·  ${AppStrings.sizeMadeFor(advice.size, LengthUnits.format(a.sizeCm, unit))}',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          const Divider(),
          _line(Icons.straighten, basisText(advice.basis)),
          _line(Icons.tune, AppStrings.forYourFit(advice.fit.label)),
          _line(Icons.table_chart_outlined, chart.isStandard ? AppStrings.standardChartNote : AppStrings.shopChartNote),
          _line(Icons.verified_outlined, confidenceText(advice.confidence)),
        ],
      ),
    ),
  );
}

Widget _line(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.blue),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: TextStyle(color: AppColors.textSecondary, height: 1.35))),
        ],
      ),
    );
