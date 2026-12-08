import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import '../models/body_landmarks.dart';

/// Finds body points with Google ML Kit pose detection, on the phone (US-028).
///
/// Photos never leave the device for measuring. Live camera frames use the
/// fast stream detector (for the outline and countdown); saved photos use the
/// slower, more accurate single-image detector (for the measurements).
class PoseService {
  PoseService._();
  static final PoseService instance = PoseService._();

  PoseDetector? _live;
  PoseDetector? _photo;

  static const Map<PoseLandmarkType, BodyPoint> _points = {
    PoseLandmarkType.nose: BodyPoint.nose,
    PoseLandmarkType.leftShoulder: BodyPoint.leftShoulder,
    PoseLandmarkType.rightShoulder: BodyPoint.rightShoulder,
    PoseLandmarkType.leftElbow: BodyPoint.leftElbow,
    PoseLandmarkType.rightElbow: BodyPoint.rightElbow,
    PoseLandmarkType.leftWrist: BodyPoint.leftWrist,
    PoseLandmarkType.rightWrist: BodyPoint.rightWrist,
    PoseLandmarkType.leftHip: BodyPoint.leftHip,
    PoseLandmarkType.rightHip: BodyPoint.rightHip,
    PoseLandmarkType.leftKnee: BodyPoint.leftKnee,
    PoseLandmarkType.rightKnee: BodyPoint.rightKnee,
    PoseLandmarkType.leftAnkle: BodyPoint.leftAnkle,
    PoseLandmarkType.rightAnkle: BodyPoint.rightAnkle,
    PoseLandmarkType.leftHeel: BodyPoint.leftHeel,
    PoseLandmarkType.rightHeel: BodyPoint.rightHeel,
  };

  /// Body points in a saved photo, or null if no person was found.
  Future<BodyLandmarks?> fromPhoto(String path) async {
    final detector = _photo ??= PoseDetector(
      options: PoseDetectorOptions(mode: PoseDetectionMode.single, model: PoseDetectionModel.accurate),
    );
    final poses = await detector.processImage(InputImage.fromFilePath(path));
    return poses.isEmpty ? null : _convert(poses.first, 0, 0);
  }

  /// Body points in one live camera frame, or null if none or the frame
  /// format isn't supported. Expects NV21 on Android and BGRA on iOS, which
  /// both arrive as a single plane.
  Future<BodyLandmarks?> fromCameraImage(CameraImage image, CameraDescription camera) async {
    final rotation = InputImageRotationValue.fromRawValue(camera.sensorOrientation);
    final raw = image.format.raw;
    final format = raw is int ? InputImageFormatValue.fromRawValue(raw) : null;
    if (rotation == null || format == null || image.planes.length != 1) return null;

    final plane = image.planes.first;
    final input = InputImage.fromBytes(
      bytes: plane.bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: plane.bytesPerRow,
      ),
    );
    final poses = await (_live ??= PoseDetector(options: PoseDetectorOptions())).processImage(input);
    if (poses.isEmpty) return null;

    // Points come back in the upright picture, which is turned a quarter
    // when the sensor is mounted sideways.
    final sideways = rotation == InputImageRotation.rotation90deg || rotation == InputImageRotation.rotation270deg;
    final w = (sideways ? image.height : image.width).toDouble();
    final h = (sideways ? image.width : image.height).toDouble();
    return _convert(poses.first, w, h);
  }

  BodyLandmarks _convert(Pose pose, double width, double height) {
    final points = <BodyPoint, LandmarkPoint>{};
    for (final entry in _points.entries) {
      final mark = pose.landmarks[entry.key];
      if (mark != null) points[entry.value] = LandmarkPoint(mark.x, mark.y, mark.likelihood);
    }
    return BodyLandmarks(points, width: width, height: height);
  }

  Future<void> close() async {
    await _live?.close();
    await _photo?.close();
    _live = null;
    _photo = null;
  }
}
