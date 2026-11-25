import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../models/measurements.dart';
import '../services/auth_service.dart';
import '../services/measurement_store.dart';
import '../services/profile_store.dart';
import '../widgets/primary_button.dart';

/// US-019: first screen of the Body scan shortcut. The camera scan is a later
/// sprint, so for now it offers sample measurements worked out from height.
class BodyScanIntroScreen extends StatefulWidget {
  const BodyScanIntroScreen({super.key});

  @override
  State<BodyScanIntroScreen> createState() => _BodyScanIntroScreenState();
}

class _BodyScanIntroScreenState extends State<BodyScanIntroScreen> {
  bool loading = false;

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
              Text(AppStrings.scanComingBody,
                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: AppColors.textSecondary)),
              const Spacer(),
              PrimaryButton(label: AppStrings.useSampleMeasurements, loading: loading, onPressed: _useSample),
            ],
          ),
        ),
      ),
    );
  }
}
