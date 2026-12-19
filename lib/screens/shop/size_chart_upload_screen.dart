import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../models/size_chart.dart';
import '../../services/size_chart_store.dart';
import '../../utils/size_chart_csv.dart';
import '../../utils/size_recommender.dart';
import '../../widgets/primary_button.dart';

/// US-065: a shop uploads its size chart as a CSV file or a photo of a
/// printed chart. The sizes are shown in a table to check and correct
/// (AC1, AC3), a missing column is named (AC2), and once saved, shoppers'
/// advice on the shop's products uses it (AC4).
class SizeChartUploadScreen extends StatefulWidget {
  const SizeChartUploadScreen({super.key});

  @override
  State<SizeChartUploadScreen> createState() => _SizeChartUploadScreenState();
}

class _EditRow {
  final TextEditingController size;
  final TextEditingController chest;
  final TextEditingController waist;
  final TextEditingController hip;

  _EditRow(SizeChartRow r)
      : size = TextEditingController(text: r.size),
        chest = TextEditingController(text: _text(r.chest)),
        waist = TextEditingController(text: _text(r.waist)),
        hip = TextEditingController(text: _text(r.hip));

  static String _text(double? v) => v == null ? '' : (v == v.roundToDouble() ? v.toInt().toString() : '$v');

  SizeChartRow toRow() => SizeChartRow(
        size: size.text.trim(),
        chest: double.tryParse(chest.text.trim()),
        waist: double.tryParse(waist.text.trim()),
        hip: double.tryParse(hip.text.trim()),
      );

  void dispose() {
    size.dispose();
    chest.dispose();
    waist.dispose();
    hip.dispose();
  }
}

class _SizeChartUploadScreenState extends State<SizeChartUploadScreen> {
  Garment garment = Garment.top;
  List<_EditRow> rows = [];
  String? error;
  bool reading = false;

  @override
  void dispose() {
    for (final r in rows) {
      r.dispose();
    }
    super.dispose();
  }

  void _show(ChartReadResult result) {
    for (final r in rows) {
      r.dispose();
    }
    setState(() {
      reading = false;
      if (result.missingColumns.isNotEmpty) {
        error = AppStrings.chartMissingColumns(result.missingColumns.map(AppStrings.measureName).join(', '));
        rows = [];
      } else if (result.rows.isEmpty) {
        error = AppStrings.chartNothingRead;
        rows = [];
      } else {
        error = null;
        rows = [for (final r in result.rows) _EditRow(r)];
      }
    });
  }

  Future<void> _pickCsv() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['csv', 'txt'],
      withData: true,
    );
    final bytes = picked?.files.single.bytes;
    if (bytes == null || !mounted) return;
    setState(() => reading = true);
    _show(SizeChartCsv.parseCsv(utf8.decode(bytes, allowMalformed: true), garment));
  }

  Future<void> _pickPhoto() async {
    final photo = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 2000);
    if (photo == null || !mounted) return;
    setState(() => reading = true);
    // Reading the text happens on the phone; the photo is never uploaded.
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final text = await recognizer.processImage(InputImage.fromFilePath(photo.path));
      if (!mounted) return;
      _show(SizeChartCsv.parsePhotoText(text.text, garment));
    } catch (_) {
      if (!mounted) return;
      setState(() {
        reading = false;
        error = AppStrings.chartNothingRead;
      });
    } finally {
      await recognizer.close();
    }
  }

  void _addRow() => setState(() => rows.add(_EditRow(const SizeChartRow(size: ''))));

  void _save() {
    final main = SizeChartCsv.requiredColumns(garment)[1];
    final clean = [
      for (final r in rows)
        if (r.toRow().size.isNotEmpty && r.toRow().valueOf(main) != null) r.toRow(),
    ];
    if (clean.isEmpty) {
      setState(() => error = AppStrings.chartNeedsRows(AppStrings.measureName(main)));
      return;
    }
    SizeChartStore.instance.saveMine(garment, clean);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.chartSaved)));
    Navigator.of(context).pop(true);
  }

  Widget _cell(TextEditingController c, {bool number = true}) => SizedBox(
        width: 72,
        child: TextField(
          controller: c,
          keyboardType: number ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
          textAlign: TextAlign.center,
          decoration: const InputDecoration(isDense: true, border: OutlineInputBorder()),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.uploadSizeChart)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(AppStrings.uploadSizeChartHelp, style: TextStyle(color: AppColors.textSecondary, height: 1.4)),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            children: [
              for (final g in Garment.values)
                ChoiceChip(
                  label: Text(AppStrings.garmentKind(g.name)),
                  selected: g == garment,
                  onSelected: (_) => setState(() => garment = g),
                ),
            ],
          ),
          const SizedBox(height: 14),
          PrimaryButton(label: AppStrings.chooseCsvFile, outlined: true, onPressed: reading ? null : _pickCsv),
          const SizedBox(height: 10),
          PrimaryButton(label: AppStrings.photoOfChart, outlined: true, onPressed: reading ? null : _pickPhoto),
          if (reading) const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
          if (error != null) ...[
            const SizedBox(height: 14),
            Text(error!, style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w600)),
          ],
          if (rows.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(AppStrings.checkChart, style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy)),
            const SizedBox(height: 8),
            // Wider than the screen on small phones, so it scrolls sideways.
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 12,
                columns: [
                  DataColumn(label: Text(AppStrings.size)),
                  DataColumn(label: Text(AppStrings.measureName('chest'))),
                  DataColumn(label: Text(AppStrings.measureName('waist'))),
                  DataColumn(label: Text(AppStrings.measureName('hip'))),
                ],
                rows: [
                  for (final r in rows)
                    DataRow(cells: [
                      DataCell(_cell(r.size, number: false)),
                      DataCell(_cell(r.chest)),
                      DataCell(_cell(r.waist)),
                      DataCell(_cell(r.hip)),
                    ]),
                ],
              ),
            ),
            TextButton.icon(onPressed: _addRow, icon: const Icon(Icons.add), label: Text(AppStrings.addSizeRow)),
            const SizedBox(height: 8),
            Text(AppStrings.chartInCm, style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            PrimaryButton(label: AppStrings.saveChart, onPressed: _save),
          ],
        ],
      ),
    );
  }
}
