import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../utils/foot_geometry.dart';
import '../widgets/primary_button.dart';

enum _Step { howTo, tapping, result }

/// US-045: shoe size from a photo of the foot on A4 paper.
///
/// 1. How to stand on the paper against a wall, then take or choose a photo.
/// 2. Tap the paper's four corners, then the heel and the longest toe.
///    A corner at the photo's edge means the paper may be cut off, so the
///    person is asked to retake the photo. They can also say that a corner
///    isn't in the photo.
/// 3. Foot length in cm and the EU, UK and US sizes.
/// The photo is only read on the phone and is not saved.
class FootScanScreen extends StatefulWidget {
  const FootScanScreen({super.key});

  @override
  State<FootScanScreen> createState() => _FootScanScreenState();
}

class _FootScanScreenState extends State<FootScanScreen> {
  _Step step = _Step.howTo;
  File? photo;
  Size? photoSize;
  final taps = <Pt>[]; // photo pixels: 4 corners, then heel, then toe
  double? footCm;

  Future<void> _takePhoto(ImageSource source) async {
    final XFile? picked;
    try {
      picked = await ImagePicker().pickImage(source: source, maxWidth: 2000, imageQuality: 90);
    } on PlatformException catch (e) {
      if (e.code != 'camera_access_denied') rethrow;
      if (mounted) _showCameraOff();
      return;
    }
    if (picked == null) return;
    final file = File(picked.path);
    final image = await decodeImageFromList(await file.readAsBytes());
    if (!mounted) return;
    setState(() {
      photo = file;
      photoSize = Size(image.width.toDouble(), image.height.toDouble());
      image.dispose();
      taps.clear();
      footCm = null;
      step = _Step.tapping;
    });
  }

  /// The phone stops asking after a few refusals, so this links to Settings.
  void _showCameraOff() {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(AppStrings.cameraOffTitle),
      action: SnackBarAction(label: AppStrings.openSettings, onPressed: openAppSettings),
    ));
  }

  void _retake(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    setState(() {
      step = _Step.howTo;
      photo = null;
      taps.clear();
    });
  }

  void _tap(Offset local, Size shown) {
    final size = photoSize!;
    final p = Pt(local.dx / shown.width * size.width, local.dy / shown.height * size.height);
    setState(() => taps.add(p));

    if (taps.length == 4) {
      final problem = FootGeometry.checkPaper(taps, width: size.width, height: size.height);
      if (problem == PaperProblem.touchesEdge) return _retake(AppStrings.paperNotInPhoto);
      if (problem == PaperProblem.badShape) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.paperCornersAgain)));
        setState(taps.clear);
      }
    } else if (taps.length == 6) {
      final cm = FootGeometry.footLengthCm(taps.sublist(0, 4), taps[4], taps[5]);
      if (!FootGeometry.isFootLengthValid(cm)) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.footTapAgain)));
        setState(() => taps.removeRange(4, 6));
        return;
      }
      setState(() {
        footCm = cm;
        step = _Step.result;
      });
    }
  }

  String get _instruction {
    if (taps.length < 4) return AppStrings.tapCorners(taps.length + 1);
    if (taps.length == 4) return AppStrings.tapHeel;
    return AppStrings.tapToe;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.shoeSize)),
      body: switch (step) {
        _Step.howTo => _howTo(),
        _Step.tapping => _tapping(),
        _Step.result => _result(),
      },
    );
  }

  Widget _howTo() {
    final steps = [AppStrings.footStep1, AppStrings.footStep2, AppStrings.footStep3];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Text(AppStrings.footHowTitle, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        const Center(child: SizedBox(width: 160, height: 200, child: CustomPaint(painter: _PaperFootPainter()))),
        const SizedBox(height: 16),
        for (var i = 0; i < steps.length; i++)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              radius: 14,
              backgroundColor: AppColors.blueSoft,
              child: Text('${i + 1}', style: TextStyle(color: AppColors.blue, fontWeight: FontWeight.w700)),
            ),
            title: Text(steps[i]),
          ),
        const SizedBox(height: 16),
        PrimaryButton(label: AppStrings.takePhoto, onPressed: () => _takePhoto(ImageSource.camera)),
        const SizedBox(height: 10),
        PrimaryButton(
            label: AppStrings.chooseFromGallery, outlined: true, onPressed: () => _takePhoto(ImageSource.gallery)),
      ],
    );
  }

  Widget _tapping() {
    final size = photoSize!;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: Text(_instruction,
              textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        ),
        if (taps.length < 4)
          TextButton(
            onPressed: () => _retake(AppStrings.paperNotInPhoto),
            child: Text(AppStrings.cornersNotVisible),
          ),
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: size.width / size.height,
              child: LayoutBuilder(
                builder: (context, box) {
                  final shown = Size(box.maxWidth, box.maxHeight);
                  return GestureDetector(
                    onTapUp: (d) => _tap(d.localPosition, shown),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.file(photo!, fit: BoxFit.fill),
                        CustomPaint(painter: _TapsPainter(taps: taps, photoSize: size)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: taps.isEmpty ? null : () => setState(taps.removeLast),
                  icon: const Icon(Icons.undo),
                  label: Text(AppStrings.undoTap),
                ),
              ),
              Expanded(
                child: TextButton.icon(
                  onPressed: () => setState(() {
                    step = _Step.howTo;
                    taps.clear();
                  }),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: Text(AppStrings.retakePhoto),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _result() {
    final cm = footCm!;
    final s = FootGeometry.shoeSizes(cm);
    final rows = [
      ('EU', FootGeometry.sizeText(s.eu)),
      (s.isChild ? AppStrings.ukKids : 'UK', FootGeometry.sizeText(s.uk)),
      (s.isChild ? AppStrings.usKids : AppStrings.usMen, FootGeometry.sizeText(s.us)),
      if (s.usWomen != null) (AppStrings.usWomen, FootGeometry.sizeText(s.usWomen!)),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Text(AppStrings.footLength, style: TextStyle(color: AppColors.textSecondary)),
        Text('${cm.toStringAsFixed(1)} cm',
            style: TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: AppColors.navy)),
        const SizedBox(height: 16),
        Card(
          elevation: 0,
          color: AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: AppColors.border),
          ),
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                ListTile(
                  title: Text(rows[i].$1),
                  trailing: Text(rows[i].$2,
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18, color: AppColors.navy)),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(AppStrings.shoeSizeNote, style: TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: 20),
        PrimaryButton(
          label: AppStrings.measureAgain,
          outlined: true,
          onPressed: () => setState(() {
            step = _Step.howTo;
            taps.clear();
          }),
        ),
      ],
    );
  }
}

/// Dots where the person tapped, and the paper outline once all four corners are in.
class _TapsPainter extends CustomPainter {
  final List<Pt> taps;
  final Size photoSize;

  _TapsPainter({required this.taps, required this.photoSize});

  @override
  void paint(Canvas canvas, Size size) {
    Offset at(Pt p) => Offset(p.x / photoSize.width * size.width, p.y / photoSize.height * size.height);
    final corners = taps.take(4).toList();
    if (corners.length == 4) {
      final o = FootGeometry.orderCorners(corners);
      final path = Path()..moveTo(at(o[0]).dx, at(o[0]).dy);
      for (final p in o.skip(1)) {
        path.lineTo(at(p).dx, at(p).dy);
      }
      path.close();
      canvas.drawPath(path, Paint()
        ..color = AppColors.blue
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2);
    }
    for (var i = 0; i < taps.length; i++) {
      final colour = i < 4 ? AppColors.blue : AppColors.tape;
      canvas.drawCircle(at(taps[i]), 9, Paint()..color = colour);
      canvas.drawCircle(at(taps[i]), 9, Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2);
    }
    if (taps.length >= 6) {
      canvas.drawLine(at(taps[4]), at(taps[5]), Paint()
        ..color = AppColors.tape
        ..strokeWidth = 3);
    }
  }

  @override
  bool shouldRepaint(_TapsPainter old) => true;
}

/// The how-to picture: a wall line, an A4 sheet and a foot with the heel at the wall.
class _PaperFootPainter extends CustomPainter {
  const _PaperFootPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final wall = Paint()
      ..color = AppColors.navy
      ..strokeWidth = 4;
    canvas.drawLine(Offset(0, size.height - 6), Offset(size.width, size.height - 6), wall);
    final paper = Rect.fromLTWH(size.width * 0.2, 8, size.width * 0.6, size.height - 16);
    canvas.drawRect(paper, Paint()..color = Colors.white);
    canvas.drawRect(paper, Paint()
      ..color = AppColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2);
    final foot = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.36, size.height * 0.18, size.width * 0.28, size.height * 0.74),
      Radius.circular(size.width * 0.14),
    );
    canvas.drawRRect(foot, Paint()..color = AppColors.blueSoft);
    canvas.drawRRect(foot, Paint()
      ..color = AppColors.blue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(_PaperFootPainter old) => false;
}
