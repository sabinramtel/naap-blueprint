import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../models/body_measure.dart';
import '../models/scan_record.dart';
import '../services/auth_service.dart';
import '../services/scan_flow.dart';
import '../services/scan_history_store.dart';
import '../services/unit_store.dart';
import '../utils/length_units.dart';
import '../utils/profile_helpers.dart';
import '../utils/progress_series.dart';
import '../widgets/primary_button.dart';

/// US-044: a line chart of one measurement across every scan.
/// Chips choose the measurement, a tap on the chart shows that scan's date
/// and value, and with a single scan the screen asks for a second one.
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  List<ScanRecord>? scans;
  BodyMeasure measure = BodyMeasure.waist;
  int? selected;

  String get _email => AuthService.instance.currentUser?.email ?? '';

  @override
  void initState() {
    super.initState();
    UnitStore.instance.load();
    ScanHistoryStore.instance.revision.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    ScanHistoryStore.instance.revision.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final list = await ScanHistoryStore.instance.loadAll(_email);
    if (mounted) {
      setState(() {
        scans = list;
        selected = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = scans;
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.progress)),
      body: list == null
          ? const Center(child: CircularProgressIndicator())
          : list.length < 2
              ? _NeedMoreScans(onScan: () => ScanFlow.start(context))
              : ValueListenableBuilder<LengthUnit>(
                  valueListenable: UnitStore.instance.unit,
                  builder: (context, unit, _) => _chart(list, unit),
                ),
    );
  }

  Widget _chart(List<ScanRecord> list, LengthUnit unit) {
    final series = ProgressSeries.from(list, measure.key);
    final pick = selected;
    final change = series.change;
    final changeText = '${change > 0 ? '+' : change < 0 ? '−' : ''}${LengthUnits.format(change.abs(), unit)}';
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in BodyMeasure.scanned)
              ChoiceChip(
                label: Text(AppStrings.measureName(m.key)),
                selected: m == measure,
                onSelected: (_) => setState(() {
                  measure = m;
                  selected = null;
                }),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Text(AppStrings.changeSinceFirst(changeText),
            style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.navy)),
        const SizedBox(height: 12),
        AspectRatio(
          aspectRatio: 1.4,
          child: LayoutBuilder(
            builder: (context, box) => GestureDetector(
              onTapDown: (d) {
                final x = (d.localPosition.dx - _ProgressPainter.padLeft) /
                    (box.maxWidth - _ProgressPainter.padLeft - _ProgressPainter.padRight);
                setState(() => selected = series.nearestIndex(x.clamp(0.0, 1.0)));
              },
              child: CustomPaint(
                size: Size(box.maxWidth, box.maxHeight),
                painter: _ProgressPainter(series: series, unit: unit, selected: pick),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (pick == null)
          Text(AppStrings.tapAPoint, style: const TextStyle(color: AppColors.textSecondary))
        else
          Card(
            elevation: 0,
            color: AppColors.blueSoft,
            child: ListTile(
              leading: const Icon(Icons.event, color: AppColors.blue),
              title: Text(ProfileHelpers.formatDate(series.points[pick].date)),
              trailing: Text(LengthUnits.format(series.points[pick].cm, unit),
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.navy)),
            ),
          ),
      ],
    );
  }
}

class _NeedMoreScans extends StatelessWidget {
  final VoidCallback onScan;

  const _NeedMoreScans({required this.onScan});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.show_chart, size: 56, color: AppColors.textSecondary),
          const SizedBox(height: 16),
          Text(AppStrings.needSecondScan, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 24),
          PrimaryButton(label: AppStrings.startBodyScan, onPressed: onScan),
        ],
      ),
    );
  }
}

class _ProgressPainter extends CustomPainter {
  final ProgressSeries series;
  final LengthUnit unit;
  final int? selected;

  static const double padLeft = 52;
  static const double padRight = 12;
  static const double padTop = 12;
  static const double padBottom = 28;

  _ProgressPainter({required this.series, required this.unit, required this.selected});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width - padLeft - padRight;
    final h = size.height - padTop - padBottom;
    Offset at(int i) => Offset(padLeft + series.xs[i] * w, padTop + (1 - series.yOf(series.points[i].cm)) * h);

    final grid = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    final r = series.range;
    for (var k = 0; k <= 3; k++) {
      final y = padTop + h * k / 3;
      canvas.drawLine(Offset(padLeft, y), Offset(size.width - padRight, y), grid);
      final cm = r.high - (r.high - r.low) * k / 3;
      _text(canvas, LengthUnits.number(cm, unit), Offset(0, y - 8), 46, TextAlign.right);
    }
    _text(canvas, ProfileHelpers.formatDate(series.points.first.date), Offset(padLeft, size.height - 18), 110,
        TextAlign.left);
    _text(canvas, ProfileHelpers.formatDate(series.points.last.date),
        Offset(size.width - padRight - 110, size.height - 18), 110, TextAlign.right);

    final line = Paint()
      ..color = AppColors.blue
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < series.points.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    canvas.drawPath(path, line);

    for (var i = 0; i < series.points.length; i++) {
      final isSelected = i == selected;
      canvas.drawCircle(at(i), isSelected ? 8 : 5, Paint()..color = isSelected ? AppColors.tape : AppColors.blue);
      canvas.drawCircle(at(i), isSelected ? 8 : 5, Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2);
    }
  }

  void _text(Canvas canvas, String text, Offset at, double width, TextAlign align) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      textAlign: align,
      textDirection: TextDirection.ltr,
    )..layout(minWidth: width, maxWidth: width);
    painter.paint(canvas, at);
  }

  @override
  bool shouldRepaint(_ProgressPainter old) => old.series != series || old.unit != unit || old.selected != selected;
}
