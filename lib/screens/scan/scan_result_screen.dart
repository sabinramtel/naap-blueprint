import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../models/measurements.dart';
import '../../services/auth_service.dart';
import '../../widgets/primary_button.dart';
import 'scan_history_screen.dart';

/// The scan's results (US-028 AC3). Values not measured from the photos are
/// labelled "Demo data" (US-035 AC4).
class ScanResultScreen extends StatelessWidget {
  final Measurements measurements;

  const ScanResultScreen({super.key, required this.measurements});

  @override
  Widget build(BuildContext context) {
    final m = measurements;
    final rows = <(String, double)>[
      (AppStrings.chest, m.chest),
      (AppStrings.waist, m.waist),
      (AppStrings.hip, m.hip),
      (AppStrings.shoulder, m.shoulder),
      (AppStrings.inseam, m.inseam),
      (AppStrings.sleeve, m.sleeve),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.yourMeasurements), automaticallyImplyLeading: false),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            if (m.isSample)
              Align(
                alignment: Alignment.centerLeft,
                child: Chip(
                  label: Text(AppStrings.demoData, style: const TextStyle(fontWeight: FontWeight.w700)),
                  backgroundColor: AppColors.tape.withValues(alpha: 0.25),
                ),
              ),
            Text(m.isSample ? AppStrings.scanDemoNote : AppStrings.scanEstimateNote,
                style: const TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 12),
            for (final (label, value) in rows)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(label, style: const TextStyle(fontSize: 16)),
                trailing: Text('${value.toStringAsFixed(1)} cm',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ),
            const SizedBox(height: 20),
            PrimaryButton(label: AppStrings.done, onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst)),
            const SizedBox(height: 12),
            PrimaryButton(
              label: AppStrings.scanHistory,
              outlined: true,
              onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute(
                builder: (_) => ScanHistoryScreen(email: AuthService.instance.currentUser?.email ?? ''),
              )),
            ),
          ],
        ),
      ),
    );
  }
}
