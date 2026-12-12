import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../models/body_measure.dart';
import '../../utils/length_units.dart';
import '../../utils/tailor_message.dart';

/// US-042: choose measurements and send them to a tailor as text.
///
/// Everything starts ticked. The preview updates as boxes change, and Share
/// opens the phone's share sheet (WhatsApp, Viber, email and the rest).
/// Only text goes out. There is no photo or avatar to attach.
Future<void> showTailorShareSheet(
  BuildContext context, {
  required String name,
  required String date,
  required LengthUnit unit,
  required Map<BodyMeasure, double> values,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _TailorSheet(name: name, date: date, unit: unit, values: values),
  );
}

class _TailorSheet extends StatefulWidget {
  final String name;
  final String date;
  final LengthUnit unit;
  final Map<BodyMeasure, double> values;

  const _TailorSheet({required this.name, required this.date, required this.unit, required this.values});

  @override
  State<_TailorSheet> createState() => _TailorSheetState();
}

class _TailorSheetState extends State<_TailorSheet> {
  late final Set<BodyMeasure> chosen = widget.values.keys.toSet();

  String get _text => TailorMessage.build(
        heading: AppStrings.tailorHeading,
        nameLabel: AppStrings.nameLabel,
        name: widget.name,
        dateLabel: AppStrings.dateLabel,
        date: widget.date,
        unitsLabel: AppStrings.unitsLabel,
        unit: widget.unit,
        values: [
          for (final m in BodyMeasure.values)
            if (chosen.contains(m) && widget.values[m] != null) (AppStrings.measureName(m.key), widget.values[m]!),
        ],
      );

  Future<void> _share() async {
    await SharePlus.instance.share(ShareParams(text: _text, subject: AppStrings.tailorHeading));
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _text));
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.copied)));
  }

  @override
  Widget build(BuildContext context) {
    final none = chosen.isEmpty;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Text(AppStrings.tailorSheetTitle, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(AppStrings.tailorSheetHelp, style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          for (final m in BodyMeasure.values)
            if (widget.values[m] != null)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: chosen.contains(m),
                title: Text(AppStrings.measureName(m.key)),
                secondary: Text(LengthUnits.format(widget.values[m]!, widget.unit),
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                onChanged: (on) => setState(() => on == true ? chosen.add(m) : chosen.remove(m)),
              ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(none ? AppStrings.chooseAtLeastOne : _text, style: const TextStyle(height: 1.4)),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: none ? null : _share,
            icon: const Icon(Icons.share),
            label: Text(AppStrings.share),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: none ? null : _copy,
            icon: const Icon(Icons.copy),
            label: Text(AppStrings.copyText),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          ),
        ],
      ),
    );
  }
}
