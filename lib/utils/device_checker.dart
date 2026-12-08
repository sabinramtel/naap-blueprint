import 'package:flutter/foundation.dart';

/// Checks whether the current device meets NAAP body-scan requirements (US-037).
///
/// US-037 Acceptance Criteria:
///  AC1  Android 10+ (API 29+) with a 12 MP camera → scan completes.
///  AC2  4 GB RAM → app stays responsive during processing.
///  AC3  Unsupported device → clear message + option to enter measurements by hand.
///  AC4  Scan uses ≤ 50 MB of mobile data.
///
/// Real device capability checks (camera resolution, free RAM) require native
/// platform channels that are wired up in a later integration sprint.  Until
/// then [DeviceChecker] exposes the same API so screens can call it without
/// change, and the stubs return true so the scan flow is always reachable in
/// development. Flip [_forceUnsupported] to true to exercise the unsupported
/// path in the emulator.
class DeviceChecker {
  DeviceChecker._();
  static final DeviceChecker instance = DeviceChecker._();

  // ── Dev toggle ──────────────────────────────────────────────────────────
  static const bool _forceUnsupported = false; // set true to test unsupported UI

  // ── Public API ───────────────────────────────────────────────────────────

  /// True when the device passes all scan requirements.
  /// Returns false immediately on web (no camera scan on web).
  Future<DeviceCheckResult> check() async {
    if (kIsWeb) {
      return DeviceCheckResult(
        supported: false,
        reason: DeviceUnsupportedReason.webPlatform,
      );
    }

    if (_forceUnsupported) {
      return DeviceCheckResult(
        supported: false,
        reason: DeviceUnsupportedReason.androidVersionTooLow,
      );
    }

    // Phase 1: stubs — always supported until native channels are wired.
    // Replace with real platform-channel calls in the integration sprint.
    final bool androidOk = await _isAndroid10OrNewer();
    final bool cameraOk = await _has12MpCamera();
    final bool ramOk = await _has4GbRam();

    if (!androidOk) {
      return DeviceCheckResult(
        supported: false,
        reason: DeviceUnsupportedReason.androidVersionTooLow,
      );
    }
    if (!cameraOk) {
      return DeviceCheckResult(
        supported: false,
        reason: DeviceUnsupportedReason.cameraResolutionTooLow,
      );
    }
    if (!ramOk) {
      return DeviceCheckResult(
        supported: false,
        reason: DeviceUnsupportedReason.insufficientRam,
      );
    }

    return const DeviceCheckResult(supported: true);
  }

  // ── Private stubs (replace with MethodChannel calls) ─────────────────────

  Future<bool> _isAndroid10OrNewer() async => true; // stub

  Future<bool> _has12MpCamera() async => true; // stub

  Future<bool> _has4GbRam() async => true; // stub
}

/// Result of [DeviceChecker.check].
class DeviceCheckResult {
  final bool supported;
  final DeviceUnsupportedReason? reason;

  const DeviceCheckResult({required this.supported, this.reason});
}

enum DeviceUnsupportedReason {
  androidVersionTooLow,
  cameraResolutionTooLow,
  insufficientRam,
  webPlatform,
}

extension DeviceUnsupportedReasonText on DeviceUnsupportedReason {
  /// Human-readable explanation shown to the user (US-037 AC3).
  String get message {
    switch (this) {
      case DeviceUnsupportedReason.androidVersionTooLow:
        return 'NAAP body scan needs Android 10 or newer. '
            'Your phone is running an earlier version.';
      case DeviceUnsupportedReason.cameraResolutionTooLow:
        return 'NAAP body scan needs a 12 MP or better camera. '
            'Your phone\'s camera may give inaccurate results.';
      case DeviceUnsupportedReason.insufficientRam:
        return 'Your phone has less than 4 GB RAM. '
            'The scan may be slow or the app may close during processing.';
      case DeviceUnsupportedReason.webPlatform:
        return 'Body scan is not supported in a web browser. '
            'Please use the NAAP Android app.';
    }
  }

  String get title {
    switch (this) {
      case DeviceUnsupportedReason.androidVersionTooLow:
        return 'Android version too low';
      case DeviceUnsupportedReason.cameraResolutionTooLow:
        return 'Camera resolution too low';
      case DeviceUnsupportedReason.insufficientRam:
        return 'Not enough RAM';
      case DeviceUnsupportedReason.webPlatform:
        return 'Not available on web';
    }
  }
}
