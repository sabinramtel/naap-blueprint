import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../models/body_measure.dart';
import '../models/family_member.dart';
import '../models/measurements.dart';
import '../services/auth_service.dart';
import '../services/family_store.dart';
import '../services/measurement_store.dart';
import '../services/profile_store.dart';
import '../services/scan_flow.dart';
import '../services/unit_store.dart';
import '../utils/length_units.dart';
import '../utils/profile_helpers.dart';
import '../widgets/measure/edit_measurement_sheet.dart';
import '../widgets/measure/measure_info_sheet.dart';
import '../widgets/measure/tailor_share_sheet.dart';
import '../widgets/measure/unit_toggle.dart';
import '../widgets/primary_button.dart';
import 'foot_scan_screen.dart';
import 'progress_screen.dart';
import 'scan/manual_measurements_screen.dart';
import 'scan/scan_history_screen.dart';

/// US-038: My measurements. Height and the six body values with their unit,
/// the scan date and a note that they are estimates, or a prompt to scan or
/// type values in when there are none yet.
///
/// The screen also gathers the Sprint 4 pieces built by the team:
/// cm/in switch (US-039, Unish), pencil to correct a value (US-040, Rujab),
/// tap a name to see how it is measured (US-041, Rujab), Share with tailor
/// (US-042), family member names in the title (US-043, Unish), Progress
/// (US-044, Rujab) and Shoe size (US-045, Rujab).
///
/// [measurements] is only a fallback for a demo. Normally the screen reads
/// MeasurementStore and refreshes when anything saves.
class MeasurementsScreen extends StatefulWidget {
  final Measurements? measurements;

  const MeasurementsScreen({super.key, this.measurements});

  @override
  State<MeasurementsScreen> createState() => _MeasurementsScreenState();
}

class _MeasurementsScreenState extends State<MeasurementsScreen> {
  Measurements? m;
  int? heightCm;
  FamilyMember? member;
  bool loading = true;

  String get _email => AuthService.instance.currentUser?.email ?? '';

  @override
  void initState() {
    super.initState();
    m = widget.measurements;
    UnitStore.instance.load();
    MeasurementStore.instance.revision.addListener(_load);
    FamilyStore.instance.revision.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    MeasurementStore.instance.revision.removeListener(_load);
    FamilyStore.instance.revision.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final saved = await MeasurementStore.instance.load(_email);
    final who = await FamilyStore.instance.active(_email);
    final profile = await ProfileStore.instance.load(_email);
    if (!mounted) return;
    setState(() {
      m = saved ?? widget.measurements;
      member = who;
      heightCm = who?.heightCm ?? profile?.heightCm;
      loading = false;
    });
  }

  String get _name => member?.name ?? AuthService.instance.currentUser?.name ?? '';

  void _open(Widget screen) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

  Map<BodyMeasure, double> _values(Measurements now) => {
        if (heightCm != null) BodyMeasure.height: heightCm!.toDouble(),
        for (final b in BodyMeasure.scanned) b: now.valueOf(b.key),
      };

  Future<void> _edit(Measurements now, BodyMeasure b) async {
    final saved = await showEditMeasurementSheet(context, email: _email, current: now, measure: b);
    if (saved && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.measurementUpdated)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = m;
    final title = member == null ? AppStrings.myMeasurements : AppStrings.measurementsOf(member!.name);
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (now != null)
            IconButton(
              tooltip: AppStrings.shareWithTailor,
              icon: const Icon(Icons.share_outlined),
              onPressed: () => showTailorShareSheet(
                context,
                name: _name,
                date: ProfileHelpers.formatDate(now.takenAt),
                unit: UnitStore.instance.unit.value,
                values: _values(now),
              ),
            ),
        ],
      ),
      body: loading && now == null
          ? const Center(child: CircularProgressIndicator())
          : now == null
              ? _empty()
              : ValueListenableBuilder<LengthUnit>(
                  valueListenable: UnitStore.instance.unit,
                  builder: (context, unit, _) => _list(now, unit),
                ),
    );
  }

  Widget _empty() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.accessibility_new, size: 64, color: AppColors.textSecondary),
          const SizedBox(height: 16),
          Text(AppStrings.noMeasurementsTitle, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(AppStrings.noMeasurementsBody,
              textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          PrimaryButton(label: AppStrings.startBodyScan, onPressed: () => ScanFlow.start(context)),
          const SizedBox(height: 10),
          PrimaryButton(
            label: AppStrings.enterByHand,
            outlined: true,
            onPressed: () => _open(const ManualMeasurementsScreen()),
          ),
        ],
      ),
    );
  }

  Widget _list(Measurements now, LengthUnit unit) {
    final values = _values(now);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                now.isSample ? AppStrings.sampleNote : AppStrings.measuredOn(ProfileHelpers.formatDate(now.takenAt)),
                style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.navy),
              ),
            ),
            const SizedBox(width: 12),
            const UnitToggle(),
          ],
        ),
        if (!now.isSample) ...[
          const SizedBox(height: 6),
          Text(AppStrings.estimateNote, style: const TextStyle(color: AppColors.textSecondary)),
        ],
        const SizedBox(height: 14),
        Card(
          elevation: 0,
          color: AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppColors.border),
          ),
          child: Column(
            children: [
              for (final b in BodyMeasure.values)
                if (values[b] != null) ...[
                  if (b != BodyMeasure.values.first) const Divider(height: 1),
                  _row(now, b, values[b]!, unit),
                ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        _action(Icons.share_outlined, AppStrings.shareWithTailor, () {
          showTailorShareSheet(context,
              name: _name, date: ProfileHelpers.formatDate(now.takenAt), unit: unit, values: values);
        }),
        _action(Icons.show_chart, AppStrings.progress, () => _open(const ProgressScreen())),
        _action(Icons.history, AppStrings.scanHistory, () => _open(ScanHistoryScreen(email: _email))),
        _action(Icons.do_not_step, AppStrings.shoeSize, () => _open(const FootScanScreen())),
      ],
    );
  }

  Widget _row(Measurements now, BodyMeasure b, double cm, LengthUnit unit) {
    final edited = now.edited.contains(b.key);
    return ListTile(
      title: InkWell(
        onTap: () => showMeasureInfoSheet(context, b.key),
        child: Row(
          children: [
            Flexible(child: Text(AppStrings.measureName(b.key))),
            const SizedBox(width: 6),
            const Icon(Icons.info_outline, size: 16, color: AppColors.textSecondary),
          ],
        ),
      ),
      subtitle: edited
          ? Text(AppStrings.edited, style: const TextStyle(color: AppColors.blue, fontWeight: FontWeight.w600))
          : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(LengthUnits.format(cm, unit),
              style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy, fontSize: 15)),
          if (b.editable)
            IconButton(
              tooltip: AppStrings.editValue,
              icon: const Icon(Icons.edit_outlined, size: 20),
              onPressed: () => _edit(now, b),
            )
          else
            const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _action(IconData icon, String label, VoidCallback onTap) => Card(
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 8),
        color: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.border),
        ),
        child: ListTile(
          leading: Icon(icon, color: AppColors.blue),
          title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      );
}
