import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../models/post.dart';
import '../../screens/body_scan_intro_screen.dart';
import '../../screens/height_screen.dart';
import '../../services/size_advice.dart';
import '../../services/size_chart_store.dart';
import '../../utils/fit_labels.dart';
import '../../utils/fit_map.dart';
import 'fit_bars.dart';
import 'size_chart_table.dart';
import 'size_reason_sheet.dart';

/// The size advice near the top of a product page.
///
/// US-062: my recommended size (AC1), what it is based on (AC2), both sizes
/// when I'm between two (AC3), and a nudge to scan or enter my height when
/// there are no measurements (AC4).
/// US-064: how the chosen size fits each body area, changing as I pick
/// another size.
/// US-067: the advice follows my preferred fit and says so; "One cut only"
/// when the shop sells a single size.
/// US-068: how sure we are, in words, the chart's date when it is old, and
/// "How we chose this size".
class SizeAdviceCard extends StatefulWidget {
  final Post post;

  const SizeAdviceCard({super.key, required this.post});

  @override
  State<SizeAdviceCard> createState() => _SizeAdviceCardState();
}

class _SizeAdviceCardState extends State<SizeAdviceCard> {
  bool loading = true;

  /// The size whose fit is shown; starts as the recommended one.
  String? chosen;

  @override
  void initState() {
    super.initState();
    SizeAdvice.instance.revision.addListener(_changed);
    SizeAdvice.instance.forPostLoaded(widget.post).then((_) {
      if (mounted) setState(() => loading = false);
    });
  }

  @override
  void dispose() {
    SizeAdvice.instance.revision.removeListener(_changed);
    super.dispose();
  }

  /// US-067 AC2: a new fit or new measurements update the advice at once.
  void _changed() {
    if (mounted) setState(() => chosen = null);
  }

  void _open(Widget screen) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: LinearProgressIndicator());
    }
    final post = widget.post;
    final advice = SizeAdvice.instance.forPost(post);
    final chart = SizeChartStore.instance.chartNow(post.shopId, post.garment);
    if (advice == null) return _noMeasurements();

    final size = chosen ?? advice.size;
    final areas = size == advice.size ? advice.areas : SizeAdvice.instance.areasFor(post, size);
    final sizes = post.sizes.isEmpty ? [for (final r in chart.rows) r.size] : post.sizes;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.blueSoft, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('${AppStrings.yourSize}: ', style: TextStyle(color: AppColors.navy)),
              Text(advice.size, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.navy)),
              const SizedBox(width: 10),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(10)),
                  child: Text(confidenceText(advice.confidence),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.blue)),
                ),
              ),
            ],
          ),
          if (advice.tighterSize != null) ...[
            const SizedBox(height: 4),
            Text(AppStrings.betweenSizes(advice.tighterSize!, advice.size),
                style: TextStyle(color: AppColors.navy, fontWeight: FontWeight.w600)),
          ],
          const SizedBox(height: 4),
          Text(basisText(advice.basis), style: TextStyle(color: AppColors.textSecondary)),
          // US-067 AC3 and AC4.
          Text(
            post.sizes.length == 1
                ? '${AppStrings.forYourFit(advice.fit.label)} · ${AppStrings.oneCutOnly}'
                : AppStrings.forYourFit(advice.fit.label),
            style: TextStyle(color: AppColors.textSecondary),
          ),
          if (chart.isOld(DateTime.now()))
            Text(AppStrings.chartFrom('${chart.updatedAt.day}/${chart.updatedAt.month}/${chart.updatedAt.year}'),
                style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 12),
          // US-064 AC3: pick another size to see how it would fit.
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in sizes)
                ChoiceChip(
                  label: Text(post.isSoldOut(s) ? '$s · ${AppStrings.soldOut}' : s),
                  selected: s == size,
                  onSelected: (_) => setState(() => chosen = s),
                ),
            ],
          ),
          if (areas.isNotEmpty) FitBars(areas: areas),
          const SizedBox(height: 8),
          Wrap(
            spacing: 4,
            children: [
              TextButton.icon(
                onPressed: () => showSizeChartSheet(context, chart, highlight: advice.size),
                icon: const Icon(Icons.table_chart_outlined),
                label: Text(AppStrings.sizeChart),
              ),
              TextButton.icon(
                onPressed: () => showSizeReasonSheet(context, advice, chart),
                icon: const Icon(Icons.help_outline),
                label: Text(AppStrings.howWeChose),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// US-062 AC4: no measurements yet.
  Widget _noMeasurements() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.blueSoft, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(AppStrings.needMeasurementsForSize, style: TextStyle(color: AppColors.navy, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () => _open(const BodyScanIntroScreen()),
                  child: Text(AppStrings.scanMyBody),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _open(const HeightScreen(editing: true)),
                  child: Text(AppStrings.enterMyHeight),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
