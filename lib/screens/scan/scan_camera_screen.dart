import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../services/pose_service.dart';
import '../../utils/blur_check.dart';
import '../../utils/capture_countdown.dart';
import '../../utils/framing_check.dart';
import '../../utils/light_check.dart';
import '../../utils/luma_frame.dart';
import '../../utils/tilt_check.dart';
import '../../widgets/scan/body_outline_overlay.dart';
import '../../widgets/scan/camera_checks_panel.dart';
import 'scan_preview_screen.dart';
import 'scan_processing_screen.dart';

/// The camera screen of the body scan.
///
/// US-028: the front photo first, then the side photo. Close cancels the scan
///         and deletes any photo already taken.
/// US-031: when every check passes and the person holds still, a 3-second
///         countdown takes the photo with a shutter sound and a flash. Leaving
///         the outline stops the countdown. The shutter button takes the photo
///         straight away.
/// Uses the outline (US-030) and the light and angle checks (US-032), and
/// shows each photo in the preview (US-033) before it is used.
///
/// Frames are analysed at most every 300 ms and one at a time, so the preview
/// stays smooth on a mid-range phone (US-037).
class ScanCameraScreen extends StatefulWidget {
  final int heightCm;

  const ScanCameraScreen({super.key, required this.heightCm});

  @override
  State<ScanCameraScreen> createState() => _ScanCameraScreenState();
}

class _ScanCameraScreenState extends State<ScanCameraScreen> {
  static const analyseEvery = Duration(milliseconds: 300);

  CameraController? camera;
  StreamSubscription<AccelerometerEvent>? tiltSub;
  late final CaptureCountdown countdown =
      CaptureCountdown(onTick: (left) => setState(() => secondsLeft = left), onFinished: _capture);

  ScanView view = ScanView.front;
  File? frontPhoto;
  FramingResult framing = FramingResult.noBody;
  bool brightEnough = true;
  bool upright = true;
  int? secondsLeft;
  bool flash = false;
  bool capturing = false;
  bool analysing = false;
  DateTime lastAnalysed = DateTime.fromMillisecondsSinceEpoch(0);
  LumaFrame? lastFrame;
  String? error;

  bool get _steady => brightEnough && upright;
  bool get _allPassed => _steady && framing.inside;

  @override
  void initState() {
    super.initState();
    _startCamera();
    tiltSub = accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval).listen((e) {
      final now = TiltCheck.isUpright(e.x, e.y, e.z);
      if (now != upright && mounted) setState(() => upright = now);
      _updateCountdown();
    });
  }

  Future<void> _startCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) throw CameraException('none', 'No camera');
      // The front camera lets people see the outline while they stand back.
      final chosen = cameras.firstWhere((c) => c.lensDirection == CameraLensDirection.front, orElse: () => cameras.first);
      final controller = CameraController(
        chosen,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: Platform.isIOS ? ImageFormatGroup.bgra8888 : ImageFormatGroup.nv21,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => camera = controller);
      await _startFrames();
    } on CameraException catch (e) {
      if (mounted) setState(() => error = e.description ?? e.code);
    }
  }

  Future<void> _startFrames() async {
    final c = camera;
    if (c == null || c.value.isStreamingImages) return;
    await c.startImageStream(_onFrame);
  }

  Future<void> _stopFrames() async {
    final c = camera;
    if (c != null && c.value.isStreamingImages) await c.stopImageStream();
  }

  void _onFrame(CameraImage image) {
    final now = DateTime.now();
    if (analysing || capturing || now.difference(lastAnalysed) < analyseEvery) return;
    analysing = true;
    lastAnalysed = now;
    final frame = _luma(image);
    lastFrame = frame;
    final light = frame != null && LightCheck.isBrightEnough(frame);
    PoseService.instance.fromCameraImage(image, camera!.description).then((body) {
      if (!mounted) return;
      setState(() {
        brightEnough = light;
        framing = FramingCheck.evaluate(body, view);
      });
      _updateCountdown();
    }).catchError((_) {}).whenComplete(() => analysing = false);
  }

  /// A copy of the brightness channel, kept for the blur check after capture.
  LumaFrame? _luma(CameraImage image) {
    if (image.planes.isEmpty) return null;
    final plane = image.planes.first;
    final bgra = image.format.group == ImageFormatGroup.bgra8888;
    return LumaFrame(
      bytes: Uint8List.fromList(plane.bytes),
      width: image.width,
      height: image.height,
      rowStride: plane.bytesPerRow,
      pixelStride: bgra ? 4 : 1,
      offset: bgra ? 1 : 0,
    );
  }

  /// Start when everything passes, stop as soon as something doesn't (US-031 AC1, AC2).
  void _updateCountdown() {
    if (capturing) return;
    if (_allPassed) {
      countdown.start();
    } else {
      countdown.cancel();
    }
  }

  Future<void> _capture() async {
    final c = camera;
    if (c == null || capturing) return;
    countdown.cancel();
    setState(() {
      capturing = true;
      flash = true;
    });
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.mediumImpact();
    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) setState(() => flash = false);
    });
    try {
      await _stopFrames();
      final shot = await c.takePicture();
      final frame = lastFrame;
      if (!mounted) return;
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ScanPreviewScreen(
          photoFile: File(shot.path),
          isFront: view == ScanView.front,
          isBlurry: frame != null && BlurCheck.isBlurry(frame),
          onRetake: () => Navigator.of(context).pop(),
          onUse: (file) {
            Navigator.of(context).pop();
            _usePhoto(file);
          },
        ),
      ));
    } on CameraException catch (e) {
      if (mounted) setState(() => error = e.description ?? e.code);
    } finally {
      if (mounted) {
        setState(() => capturing = false);
        if (camera != null && error == null) await _startFrames();
      }
    }
  }

  void _usePhoto(File file) {
    if (view == ScanView.front) {
      setState(() {
        frontPhoto = file;
        view = ScanView.side;
        framing = FramingResult.noBody;
      });
      return;
    }
    final front = frontPhoto!;
    frontPhoto = null; // handed over, so closing this screen no longer deletes it
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => ScanProcessingScreen(front: front, side: file, heightCm: widget.heightCm),
    ));
  }

  /// US-028 AC4: closing cancels the scan and keeps no photo.
  Future<void> _close() async {
    countdown.cancel();
    final photo = frontPhoto;
    frontPhoto = null;
    if (photo != null && await photo.exists()) await photo.delete();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    countdown.cancel();
    tiltSub?.cancel();
    final photo = frontPhoto;
    if (photo != null) photo.delete().catchError((_) => photo);
    camera?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = camera;
    final checks = [
      CameraCheck(label: AppStrings.checkLight, passed: brightEnough, failMessage: AppStrings.findMoreLight),
      CameraCheck(label: AppStrings.checkUpright, passed: upright, failMessage: AppStrings.holdUpright),
      CameraCheck(label: AppStrings.checkInOutline, passed: framing.inside, failMessage: AppStrings.moveIntoOutline),
    ];
    final front = view == ScanView.front;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (error != null)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white)),
                  ),
                )
              else if (c == null || !c.value.isInitialized)
                const Center(child: CircularProgressIndicator(color: Colors.white))
              else
                Center(child: CameraPreview(c)),
              if (c != null && error == null) BodyOutlineOverlay(view: view, framing: framing),
              // Step and instruction
              Positioned(
                left: 16,
                right: 64,
                bottom: 150,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${front ? AppStrings.frontPhoto : AppStrings.sidePhoto} (${front ? 1 : 2}/2)',
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(front ? AppStrings.frontPhotoHint : AppStrings.sidePhotoHint,
                        style: const TextStyle(color: Colors.white70)),
                    const SizedBox(height: 10),
                    CameraChecksPanel(checks: checks),
                  ],
                ),
              ),
              // Countdown
              if (secondsLeft != null)
                Center(
                  child: Semantics(
                    liveRegion: true,
                    label: '${AppStrings.holdStill} $secondsLeft',
                    child: Text('$secondsLeft',
                        style: const TextStyle(color: Colors.white, fontSize: 120, fontWeight: FontWeight.w800)),
                  ),
                ),
              // Flash when the photo is taken (US-031 AC3)
              IgnorePointer(
                child: AnimatedOpacity(
                  opacity: flash ? 0.9 : 0,
                  duration: const Duration(milliseconds: 120),
                  child: Container(color: Colors.white),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  tooltip: AppStrings.closeScan,
                  onPressed: _close,
                  icon: const Icon(Icons.close, color: Colors.white, size: 30),
                ),
              ),
              // Shutter: active once light and angle pass (US-032 AC1, AC4; US-031 AC4)
              Positioned(
                left: 0,
                right: 0,
                bottom: 28,
                child: Center(
                  child: Semantics(
                    button: true,
                    enabled: _steady && !capturing,
                    label: AppStrings.takePhoto,
                    child: GestureDetector(
                      onTap: _steady && !capturing ? _capture : null,
                      child: Container(
                        width: 78,
                        height: 78,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _steady ? Colors.white : Colors.white24,
                          border: Border.all(color: _steady ? AppColors.blue : Colors.white38, width: 5),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
