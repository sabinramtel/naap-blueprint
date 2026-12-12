import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../screens/scan/camera_permission_screen.dart';
import '../screens/scan/scan_camera_screen.dart';
import '../screens/scan/scan_tips_screen.dart';
import '../screens/scan/device_unsupported_screen.dart';
import '../utils/device_checker.dart';
import 'auth_service.dart';
import 'family_store.dart';
import 'profile_store.dart';
import 'scan_history_store.dart';

/// The steps from tapping "Start body scan" to the camera (US-028).
///
/// 1. Phone check (US-037): an unsupported phone goes to the manual option.
/// 2. Tips (US-029), with Skip tips once the person has scanned before.
/// 3. Camera permission (US-034): explained before the phone asks.
/// 4. Camera (US-028, US-030 to US-032).
class ScanFlow {
  ScanFlow._();

  static String get _email => AuthService.instance.currentUser?.email ?? '';

  static Future<void> start(BuildContext context) async {
    final navigator = Navigator.of(context);
    final device = await DeviceChecker.instance.check();
    if (!device.supported) {
      navigator.push(MaterialPageRoute(
        builder: (_) => DeviceUnsupportedScreen(reason: device.reason!, userEmail: _email),
      ));
      return;
    }
    final scannedBefore = (await ScanHistoryStore.instance.loadAll(_email)).isNotEmpty;
    navigator.push(MaterialPageRoute(builder: (_) => ScanTipsScreen(scannedBefore: scannedBefore)));
  }

  /// From the tips or permission screen: straight to the camera when access
  /// is already allowed, otherwise explain first. Replaces the current screen
  /// so Back from the camera returns to where the scan started.
  static Future<void> openCamera(BuildContext context) async {
    final navigator = Navigator.of(context);
    final status = await Permission.camera.status;
    if (status.isGranted) {
      final heightCm = await heightOfCurrentUser();
      navigator.pushReplacement(MaterialPageRoute(builder: (_) => ScanCameraScreen(heightCm: heightCm)));
    } else {
      navigator.pushReplacement(MaterialPageRoute(builder: (_) => const CameraPermissionScreen()));
    }
  }

  /// Height from the profile, used as the scan's scale (US-012).
  /// US-043: when scanning a family member, their own height is used instead.
  static Future<int> heightOfCurrentUser() async {
    final member = await FamilyStore.instance.active(_email);
    if (member != null) return member.heightCm;
    return (await ProfileStore.instance.load(_email))?.heightCm ?? 165;
  }
}
