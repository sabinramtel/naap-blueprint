import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../models/measurements.dart';
import '../services/auth_service.dart';
import '../services/measurement_store.dart';
import '../services/profile_store.dart';
import '../services/scan_flow.dart';
import '../widgets/primary_button.dart';

/// US-019: first screen of the Body scan shortcut.
/// US-029: Start body scan opens the tips, then the camera (ScanFlow).
/// Sample measurements from height stay as a quick demo option.
class BodyScanIntroScreen extends StatefulWidget {
  const BodyScanIntroScreen({super.key});

  @override
  State<BodyScanIntroScreen> createState() => _BodyScanIntroScreenState();
}

class _BodyScanIntroScreenState extends State<BodyScanIntroScreen> {
  bool loading = false;
  bool starting = false;

  Future<void> _start() async {
    setState(() => starting = true);
    await ScanFlow.start(context);
    if (mounted) setState(() => starting = false);
  }

  Future<void> _useSample() async {
    setState(() => loading = true);
    final email = AuthService.instance.currentUser?.email ?? '';
    final profile = await ProfileStore.instance.load(email);
    await MeasurementStore.instance.save(email, Measurements.sample(profile?.heightCm ?? 165));
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.bodyScan)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const Icon(Icons.accessibility_new, size: 96, color: AppColors.blue),
              const SizedBox(height: 20),
              Text(AppStrings.scanIntroBody,
                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: AppColors.textSecondary)),
              const Spacer(),
              PrimaryButton(label: AppStrings.startBodyScan, loading: starting, onPressed: _start),
              const SizedBox(height: 12),
              PrimaryButton(
                  label: AppStrings.useSampleMeasurements, outlined: true, loading: loading, onPressed: _useSample),
            ],
          ),
        ),
      ),
    );
  }
}
