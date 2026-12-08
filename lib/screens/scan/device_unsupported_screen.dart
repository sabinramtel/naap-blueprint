import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../constants/app_colors.dart';
import '../../models/measurements.dart';
import '../../utils/device_checker.dart';
import '../measurements_screen.dart';

/// Shown when [DeviceChecker] reports the phone cannot run a body scan (US-037).
///
/// Acceptance Criteria (US-037):
///  AC3  Unsupported device → clear message + option to enter measurements by hand.
///
/// [reason] is the specific incompatibility from [DeviceChecker.check].
/// [onEnterManually] navigates to [ManualMeasurementsScreen].
class DeviceUnsupportedScreen extends StatelessWidget {
  final DeviceUnsupportedReason reason;
  final String userEmail;

  const DeviceUnsupportedScreen({
    super.key,
    required this.reason,
    required this.userEmail,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        title: const Text(
          'Body scan',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Illustration ──
            Center(
              child: Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.smartphone_outlined,
                  size: 44,
                  color: AppColors.error,
                ),
              ),
            ),
            const SizedBox(height: 28),

            // ── Title ──
            Text(
              reason.title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),

            // ── Explanation (US-037 AC3: clear message) ──
            Text(
              reason.message,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 15,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),

            // ── Settings shortcut (Android) ──
            if (reason == DeviceUnsupportedReason.androidVersionTooLow) ...[
              const Text(
                'You can still use NAAP by entering your measurements by hand below.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 8),
            ],

            // ── Open Settings (camera permission path) ──
            if (reason == DeviceUnsupportedReason.cameraResolutionTooLow) ...[
              OutlinedButton.icon(
                onPressed: () => SystemNavigator.pop(), // placeholder; replace with app_settings pkg
                icon: const Icon(Icons.settings_outlined, size: 18),
                label: const Text('Open phone settings'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.blue,
                  side: const BorderSide(color: AppColors.blue),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            const Spacer(),

            // ── Enter measurements by hand (US-037 AC3) ──
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MeasurementsScreen(measurements: Measurements.sample(170)),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Enter measurements by hand',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // ── Back ──
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  'Go back',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
