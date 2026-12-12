import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../constants/app_strings.dart';
import '../../models/body_measure.dart';
import '../../models/measurements.dart';
import '../../services/measurement_store.dart';
import '../../services/unit_store.dart';
import '../../utils/length_units.dart';
import '../primary_button.dart';

/// US-040: correct one measurement by hand.
///
/// The sheet opens with the current value in the chosen unit. A value outside
/// the realistic range shows a message and is not saved. A saved value is
/// marked as edited, and because Home and the size guide read the same
/// MeasurementStore, recommendations use it straight away.
/// Returns true when a new value was saved.
Future<bool> showEditMeasurementSheet(
  BuildContext context, {
  required String email,
  required Measurements current,
  required BodyMeasure measure,
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _EditSheet(email: email, current: current, measure: measure),
  );
  return saved ?? false;
}

class _EditSheet extends StatefulWidget {
  final String email;
  final Measurements current;
  final BodyMeasure measure;

  const _EditSheet({required this.email, required this.current, required this.measure});

  @override
  State<_EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends State<_EditSheet> {
  late final LengthUnit unit = UnitStore.instance.unit.value;
  late final double original = widget.current.valueOf(widget.measure.key);
  late final TextEditingController field = TextEditingController(text: LengthUnits.number(original, unit));
  String? error;
  bool saving = false;

  @override
  void dispose() {
    field.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final m = widget.measure;
    final cm = LengthUnits.parse(field.text, unit, originalCm: original);
    if (cm == null) {
      setState(() => error = AppStrings.enterANumber);
      return;
    }
    if (!m.inRange(cm)) {
      setState(() => error = AppStrings.valueRange(LengthUnits.format(m.minCm, unit), LengthUnits.format(m.maxCm, unit)));
      return;
    }
    if (cm == original) {
      Navigator.of(context).pop(false);
      return;
    }
    setState(() => saving = true);
    await MeasurementStore.instance.save(widget.email, widget.current.copyWithValue(m.key, cm));
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final label = AppStrings.measureName(widget.measure.key);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(AppStrings.editMeasure(label), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          TextField(
            controller: field,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
            decoration: InputDecoration(
              labelText: label,
              suffixText: LengthUnits.symbol(unit),
              errorText: error,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) {
              if (error != null) setState(() => error = null);
            },
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 20),
          PrimaryButton(label: AppStrings.save, loading: saving, onPressed: _save),
        ],
      ),
    );
  }
}
