import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../services/scan_flow.dart';
import '../../widgets/primary_button.dart';

/// US-029: tips before the camera opens: what to wear, what light to use and
/// how far to stand, each with a picture. Someone who has scanned before can
/// skip them. Every line comes from AppStrings, so it shows in Nepali too.
class ScanTipsScreen extends StatelessWidget {
  final bool scannedBefore;

  const ScanTipsScreen({super.key, required this.scannedBefore});

  @override
  Widget build(BuildContext context) {
    final tips = [
      (Icons.checkroom, AppStrings.tipWearTitle, AppStrings.tipWearBody),
      (Icons.wb_sunny_outlined, AppStrings.tipLightTitle, AppStrings.tipLightBody),
      (Icons.straighten, AppStrings.tipDistanceTitle, AppStrings.tipDistanceBody),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.scanTipsTitle),
        actions: [
          if (scannedBefore)
            TextButton(onPressed: () => ScanFlow.openCamera(context), child: Text(AppStrings.skipTips)),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                itemCount: tips.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (context, i) {
                  final (icon, title, body) = tips[i];
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: const BoxDecoration(color: AppColors.blueSoft, shape: BoxShape.circle),
                          child: Icon(icon, size: 34, color: AppColors.blue),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                              const SizedBox(height: 4),
                              Text(body, style: const TextStyle(color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: PrimaryButton(label: AppStrings.openCamera, onPressed: () => ScanFlow.openCamera(context)),
            ),
          ],
        ),
      ),
    );
  }
}
