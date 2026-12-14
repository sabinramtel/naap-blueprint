import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../utils/foot_geometry.dart';
import '../../utils/garment_geometry.dart';
import '../../widgets/primary_button.dart';

enum _Step { howTo, tapping, result }

/// US-049: measures a garment laid flat next to an A4 sheet.
///
/// 1. How to lay it out (AC1), then take or choose a photo.
/// 2. Tap the paper's four corners, then both ends of the chest, the length
///    and the sleeve. "No sleeves" skips the last one. A corner at the photo's
///    edge means the paper may be cut off, so the photo is retaken (AC4).
/// 3. Chest, length and sleeve in cm (AC2), each one can be corrected (AC3).
///
/// Pops with the measurements as {'chest': cm, 'length': cm, 'sleeve': cm}.
/// The photo is only read on the phone and is never saved.
class GarmentScanScreen extends StatefulWidget {
  const GarmentScanScreen({super.key});

  @override
  State<GarmentScanScreen> createState() => _GarmentScanScreenState();
}

class _GarmentScanScreenState extends State<GarmentScanScreen> {
  static const List<GarmentPart> parts = GarmentPart.values; // chest, length, sleeve

  _Step step = _Step.howTo;
  File? photo;
  Size? photoSize;
  final taps = <Pt>[]; // photo pixels: 4 corners, then two per part
  bool noSleeves = false;
  final Map<GarmentPart, TextEditingController> results = {};

  int get _pointsNeeded => 4 + 2 * (noSleeves ? parts.length - 1 : parts.length);

  Future<void> _takePhoto(ImageSource source) async {
    final picked = await ImagePicker().pickImage(source: source, maxWidth: 2000, imageQuality: 90);
    if (picked == null) return;
    final file = File(picked.path);
    final image = await decodeImageFromList(await file.readAsBytes());
    if (!mounted) return;
    setState(() {
      photo = file;
      photoSize = Size(image.width.toDouble(), image.height.toDouble());
      image.dispose();
      taps.clear();
      noSleeves = false;
      step = _Step.tapping;
    });
  }

  void _restart(String? message) {
    if (message != null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    setState(() {
      step = _Step.howTo;
      photo = null;
      taps.clear();
    });
  }

  void _tap(Offset local, Size shown) {
    final size = photoSize!;
    setState(() => taps.add(Pt(local.dx / shown.width * size.width, local.dy / shown.height * size.height)));

    if (taps.length == 4) {
      final problem = FootGeometry.checkPaper(taps, width: size.width, height: size.height);
      if (problem == PaperProblem.touchesEdge) return _restart(AppStrings.paperNotInPhoto);
      if (problem == PaperProblem.badShape) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.paperCornersAgain)));
        setState(taps.clear);
      }
      return;
    }
    // After each pair of points, check that measurement makes sense.
    if (taps.length > 4 && taps.length.isEven) {
      final part = parts[(taps.length - 6) ~/ 2];
      final cm = GarmentGeometry.distanceCm(taps.sublist(0, 4), taps[taps.length - 2], taps.last);
      if (!GarmentGeometry.isValid(part, cm)) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.garmentTapAgain)));
        setState(() => taps.removeRange(taps.length - 2, taps.length));
        return;
      }
    }
    if (taps.length == _pointsNeeded) _finish();
  }

  void _skipSleeves() {
    setState(() => noSleeves = true);
    if (taps.length == _pointsNeeded) _finish();
  }

  void _finish() {
    final corners = taps.sublist(0, 4);
    for (final c in results.values) {
      c.dispose();
    }
    results.clear();
    for (var i = 0; i < (noSleeves ? parts.length - 1 : parts.length); i++) {
      final cm = GarmentGeometry.distanceCm(corners, taps[4 + 2 * i], taps[5 + 2 * i]);
      results[parts[i]] = TextEditingController(text: cm.toStringAsFixed(1));
    }
    setState(() => step = _Step.result);
  }

  void _save() {
    final out = <String, double>{};
    for (final e in results.entries) {
      final v = double.tryParse(e.value.text.trim());
      if (v == null || !GarmentGeometry.isValid(e.key, v)) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.garmentValueOff)));
        return;
      }
      out[e.key.name] = v;
    }
    Navigator.of(context).pop(out);
  }

  String get _instruction {
    if (taps.length < 4) return AppStrings.tapCorners(taps.length + 1);
    final i = (taps.length - 4) ~/ 2;
    final second = (taps.length - 4).isOdd;
    return AppStrings.tapGarmentEnd(AppStrings.garmentPartName(parts[i].name), second ? 2 : 1);
  }

  @override
  void dispose() {
    for (final c in results.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.scanGarment)),
      body: switch (step) {
        _Step.howTo => _howTo(),
        _Step.tapping => _tapping(),
        _Step.result => _result(),
      },
    );
  }

  Widget _howTo() {
    final steps = [AppStrings.garmentStep1, AppStrings.garmentStep2, AppStrings.garmentStep3];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Text(AppStrings.garmentHowTitle, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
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
    final onSleeve = !noSleeves && taps.length == 8;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: Text(_instruction,
              textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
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
                        // Decoded at the size it is shown, not the full photo.
                        Image.file(photo!, fit: BoxFit.fill, cacheWidth: (shown.width * MediaQuery.devicePixelRatioOf(context)).round()),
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
              if (onSleeve)
                Expanded(child: TextButton(onPressed: _skipSleeves, child: Text(AppStrings.noSleeves)))
              else
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => _restart(null),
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
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Text(AppStrings.garmentMeasurements, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text(AppStrings.garmentCorrectHelp, style: TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: 16),
        for (final e in results.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextField(
              controller: e.value,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
              decoration: InputDecoration(
                labelText: AppStrings.garmentPartName(e.key.name),
                suffixText: 'cm',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        const SizedBox(height: 8),
        PrimaryButton(label: AppStrings.save, onPressed: _save),
        const SizedBox(height: 10),
        PrimaryButton(label: AppStrings.measureAgain, outlined: true, onPressed: () => _restart(null)),
      ],
    );
  }
}

/// Dots where the person tapped, the paper outline, and a line for each measurement.
class _TapsPainter extends CustomPainter {
  final List<Pt> taps;
  final Size photoSize;

  _TapsPainter({required this.taps, required this.photoSize});

  @override
  void paint(Canvas canvas, Size size) {
    Offset at(Pt p) => Offset(p.x / photoSize.width * size.width, p.y / photoSize.height * size.height);
    if (taps.length >= 4) {
      final o = FootGeometry.orderCorners(taps.sublist(0, 4));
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
    for (var i = 5; i < taps.length; i += 2) {
      canvas.drawLine(at(taps[i - 1]), at(taps[i]), Paint()
        ..color = AppColors.tape
        ..strokeWidth = 3);
    }
    for (var i = 0; i < taps.length; i++) {
      canvas.drawCircle(at(taps[i]), 9, Paint()..color = i < 4 ? AppColors.blue : AppColors.tape);
      canvas.drawCircle(at(taps[i]), 9, Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2);
    }
  }

  @override
  bool shouldRepaint(_TapsPainter old) => true;
}
