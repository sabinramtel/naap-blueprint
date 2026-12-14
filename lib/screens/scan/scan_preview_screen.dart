import 'dart:io';

import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';

/// Shows the captured photo for review before it is sent to processing (US-033).
///
/// Acceptance Criteria:
///  AC1  After capture → show preview with Retake / Use photo.
///  AC2  Retake → delete the previous photo, reopen camera.
///  AC3  Blurry photo → warn and ask to retake.
///  AC4  Use photo → move to next step.
///
/// [photoFile]   the captured image (front or side).
/// [isFront]     true for the front photo, false for the side photo.
/// [isBlurry]    detected by the camera screen before pushing here; when true
///               the warning banner is shown automatically (AC3).
/// [onRetake]    called when the user confirms they want a new shot; the caller
///               is responsible for deleting [photoFile] and reopening the camera.
/// [onUse]       called when the user accepts the photo; passes the file back.
class ScanPreviewScreen extends StatefulWidget {
  final File photoFile;
  final bool isFront;
  final bool isBlurry;
  final VoidCallback onRetake;
  final ValueChanged<File> onUse;

  const ScanPreviewScreen({
    super.key,
    required this.photoFile,
    required this.isFront,
    required this.isBlurry,
    required this.onRetake,
    required this.onUse,
  });

  @override
  State<ScanPreviewScreen> createState() => _ScanPreviewScreenState();
}

class _ScanPreviewScreenState extends State<ScanPreviewScreen> {
  bool _confirmingRetake = false;

  String get _stepLabel => widget.isFront ? 'Front photo' : 'Side photo';

  // ── Retake flow (US-033 AC1 & AC2) ───────────────────────────────────────

  void _handleRetakeTap() {
    setState(() => _confirmingRetake = true);
  }

  void _cancelRetake() {
    setState(() => _confirmingRetake = false);
  }

  Future<void> _confirmRetake() async {
    // Delete the rejected photo so it is not kept (US-033 AC2).
    try {
      if (await widget.photoFile.exists()) {
        await widget.photoFile.delete();
      }
    } catch (_) {
      // Deletion failure is non-fatal; the camera will overwrite on next shot.
    }
    if (mounted) widget.onRetake();
  }

  // ── Accept flow (US-033 AC4) ──────────────────────────────────────────────

  void _handleUseTap() {
    widget.onUse(widget.photoFile);
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // ── Full-screen photo preview ──
            Image.file(
              widget.photoFile,
              fit: BoxFit.contain,
              // Decode at screen width, not the full camera photo: much less memory.
              cacheWidth: (MediaQuery.sizeOf(context).width * MediaQuery.devicePixelRatioOf(context)).round(),
            ),

            // ── Top bar: step label ──
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _TopBar(label: _stepLabel),
            ),

            // ── Blurry warning banner (US-033 AC3) ──
            if (widget.isBlurry)
              Positioned(
                top: 56,
                left: 16,
                right: 16,
                child: const _BlurryBanner(),
              ),

            // ── Retake confirmation sheet ──
            if (_confirmingRetake)
              _RetakeConfirmSheet(
                onCancel: _cancelRetake,
                onConfirm: _confirmRetake,
              ),

            // ── Bottom action bar ──
            if (!_confirmingRetake)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: _BottomBar(
                  onRetake: _handleRetakeTap,
                  onUse: _handleUseTap,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Sub-widgets ──────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  final String label;
  const _TopBar({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      color: Colors.black54,
      alignment: Alignment.center,
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Shown when the camera detected motion blur before pushing to preview (US-033 AC3).
class _BlurryBanner extends StatelessWidget {
  const _BlurryBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              AppStrings.scanPhotoBlurry,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

/// Retake / Use photo action bar (US-033 AC1).
class _BottomBar extends StatelessWidget {
  final VoidCallback onRetake;
  final VoidCallback onUse;

  const _BottomBar({required this.onRetake, required this.onUse});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black87,
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: onRetake,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white54),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Retake', style: TextStyle(fontSize: 16)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: onUse,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Use photo', style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Slide-up confirmation before discarding the photo (US-033 AC1 & AC2).
class _RetakeConfirmSheet extends StatelessWidget {
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  const _RetakeConfirmSheet({required this.onCancel, required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: GestureDetector(
        onTap: onCancel, // tap outside → cancel
        child: Container(
          color: Colors.black54,
          alignment: Alignment.bottomCenter,
          child: GestureDetector(
            onTap: () {}, // absorb taps inside sheet
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Retake this photo?',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'The photo will be deleted and the camera will reopen.',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: onConfirm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Yes, retake', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: onCancel,
                      child: Text(
                        'Cancel',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
