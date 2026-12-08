import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../services/scan_flow.dart';
import '../../widgets/primary_button.dart';
import 'manual_measurements_screen.dart';

/// US-034: says why NAAP needs the camera before the phone asks, and what to
/// do if access was refused. Measurements can always be typed in by hand.
class CameraPermissionScreen extends StatefulWidget {
  const CameraPermissionScreen({super.key});

  @override
  State<CameraPermissionScreen> createState() => _CameraPermissionScreenState();
}

class _CameraPermissionScreenState extends State<CameraPermissionScreen> with WidgetsBindingObserver {
  bool denied = false;
  bool asking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _showDeniedIfAlreadyRefused();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _showDeniedIfAlreadyRefused() async {
    final status = await Permission.camera.status;
    if (mounted && status.isPermanentlyDenied) setState(() => denied = true);
  }

  /// Back from the phone's settings: carry on if access is now allowed.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && denied) _continueIfAllowed();
  }

  Future<void> _continueIfAllowed() async {
    if ((await Permission.camera.status).isGranted && mounted) await ScanFlow.openCamera(context);
  }

  Future<void> _ask() async {
    setState(() => asking = true);
    final status = await Permission.camera.request();
    if (!mounted) return;
    setState(() => asking = false);
    if (status.isGranted) {
      await ScanFlow.openCamera(context);
    } else {
      setState(() => denied = true);
    }
  }

  void _enterByHand() =>
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const ManualMeasurementsScreen()));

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
              Icon(denied ? Icons.no_photography_outlined : Icons.photo_camera_outlined,
                  size: 88, color: denied ? AppColors.error : AppColors.blue),
              const SizedBox(height: 20),
              Text(denied ? AppStrings.cameraOffTitle : AppStrings.cameraWhyTitle,
                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              Text(denied ? AppStrings.cameraOffBody : AppStrings.cameraWhyBody,
                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: AppColors.textSecondary)),
              if (!denied) ...[
                const SizedBox(height: 12),
                Text(AppStrings.cameraWhyPrivacy,
                    textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary)),
              ],
              const Spacer(),
              if (denied)
                PrimaryButton(label: AppStrings.openSettings, onPressed: openAppSettings)
              else
                PrimaryButton(label: AppStrings.continueText, loading: asking, onPressed: _ask),
              const SizedBox(height: 12),
              PrimaryButton(label: AppStrings.enterManually, outlined: true, onPressed: _enterByHand),
            ],
          ),
        ),
      ),
    );
  }
}
