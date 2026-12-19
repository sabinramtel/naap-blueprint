import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../constants/app_strings.dart';
import '../../models/measurements.dart';
import '../../services/auth_service.dart';
import '../../services/measurement_store.dart';
import '../../services/profile_store.dart';
import '../../widgets/primary_button.dart';

/// US-034 AC4: without the camera, measurements can still be typed in.
/// Starts from the saved values, or from the height-based estimate.
class ManualMeasurementsScreen extends StatefulWidget {
  const ManualMeasurementsScreen({super.key});

  @override
  State<ManualMeasurementsScreen> createState() => _ManualMeasurementsScreenState();
}

class _ManualMeasurementsScreenState extends State<ManualMeasurementsScreen> {
  final formKey = GlobalKey<FormState>();
  final fields = List.generate(6, (_) => TextEditingController());
  bool loading = true;
  bool saving = false;

  /// Realistic adult ranges in cm, in the same order as the fields.
  static const ranges = [(60.0, 160.0), (50.0, 160.0), (60.0, 170.0), (30.0, 65.0), (55.0, 100.0), (45.0, 80.0)];

  String get _email => AuthService.instance.currentUser?.email ?? '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final saved = await MeasurementStore.instance.load(_email);
    final m = saved ?? Measurements.sample((await ProfileStore.instance.load(_email))?.heightCm ?? 165);
    final values = [m.chest, m.waist, m.hip, m.shoulder, m.inseam, m.sleeve];
    for (var i = 0; i < 6; i++) {
      fields[i].text = values[i].toStringAsFixed(values[i] % 1 == 0 ? 0 : 1);
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  void dispose() {
    for (final c in fields) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => saving = true);
    final v = [for (final c in fields) double.parse(c.text.trim())];
    await MeasurementStore.instance.save(
      _email,
      Measurements(
        chest: v[0],
        waist: v[1],
        hip: v[2],
        shoulder: v[3],
        inseam: v[4],
        sleeve: v[5],
        takenAt: DateTime.now(),
        // US-068 AC2: size advice says these were typed in, not scanned.
        typed: true,
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.manualSaved)));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final labels = [AppStrings.chest, AppStrings.waist, AppStrings.hip, AppStrings.shoulder, AppStrings.inseam, AppStrings.sleeve];
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.manualTitle)),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  for (var i = 0; i < 6; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: TextFormField(
                        controller: fields[i],
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                        decoration: InputDecoration(labelText: labels[i], suffixText: 'cm', border: const OutlineInputBorder()),
                        validator: (text) {
                          final value = double.tryParse((text ?? '').trim());
                          final (low, high) = ranges[i];
                          return value == null || value < low || value > high ? AppStrings.checkValue : null;
                        },
                      ),
                    ),
                  const SizedBox(height: 8),
                  PrimaryButton(label: AppStrings.save, loading: saving, onPressed: _save),
                ],
              ),
            ),
    );
  }
}
