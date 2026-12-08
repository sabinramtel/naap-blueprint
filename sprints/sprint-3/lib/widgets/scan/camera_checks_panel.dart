import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';

/// One check shown on the camera screen (US-032).
class CameraCheck {
  final String label;
  final bool passed;

  /// Shown instead of the label while the check fails.
  final String failMessage;

  const CameraCheck({required this.label, required this.passed, required this.failMessage});
}

/// The list of camera checks, each with a green tick when it passes (US-032).
/// The shutter is only active when [allPassed] is true.
class CameraChecksPanel extends StatelessWidget {
  final List<CameraCheck> checks;

  const CameraChecksPanel({super.key, required this.checks});

  static bool allPassed(List<CameraCheck> checks) => checks.every((c) => c.passed);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(14)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final check in checks)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Semantics(
                label: check.passed ? check.label : check.failMessage,
                excludeSemantics: true,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(check.passed ? Icons.check_circle : Icons.error_outline,
                        size: 20, color: check.passed ? AppColors.success : AppColors.tape),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(check.passed ? check.label : check.failMessage,
                          style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
