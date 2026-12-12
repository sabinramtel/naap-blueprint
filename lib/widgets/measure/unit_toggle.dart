import 'package:flutter/material.dart';

import '../../services/unit_store.dart';
import '../../utils/length_units.dart';

/// cm / in switch (US-039). Changing it updates every screen that shows
/// measurements, because they all listen to [UnitStore.unit].
class UnitToggle extends StatefulWidget {
  const UnitToggle({super.key});

  @override
  State<UnitToggle> createState() => _UnitToggleState();
}

class _UnitToggleState extends State<UnitToggle> {
  @override
  void initState() {
    super.initState();
    UnitStore.instance.load();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<LengthUnit>(
      valueListenable: UnitStore.instance.unit,
      builder: (context, unit, _) => SegmentedButton<LengthUnit>(
        showSelectedIcon: false,
        style: const ButtonStyle(visualDensity: VisualDensity.compact),
        segments: const [
          ButtonSegment(value: LengthUnit.cm, label: Text('cm')),
          ButtonSegment(value: LengthUnit.inch, label: Text('in')),
        ],
        selected: {unit},
        onSelectionChanged: (picked) => UnitStore.instance.change(picked.first),
      ),
    );
  }
}
