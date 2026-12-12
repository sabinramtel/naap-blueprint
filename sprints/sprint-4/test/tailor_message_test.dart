import 'package:flutter_test/flutter_test.dart';
import 'package:naap/utils/length_units.dart';
import 'package:naap/utils/tailor_message.dart';

String message(LengthUnit unit, List<(String, double)> values) => TailorMessage.build(
      heading: 'Body measurements from NAAP',
      nameLabel: 'Name',
      name: 'Sajana Ck',
      dateLabel: 'Date',
      date: '10 Dec 2026',
      unitsLabel: 'Units',
      unit: unit,
      values: values,
    );

void main() {
  test('the message has the name, date and each value with its unit', () {
    final text = message(LengthUnit.cm, [('Chest', 88.5), ('Waist', 72)]);
    expect(text,
        'Body measurements from NAAP\nName: Sajana Ck\nDate: 10 Dec 2026\nUnits: cm\n\nChest: 88.5 cm\nWaist: 72.0 cm');
  });

  test('only the chosen measurements are included', () {
    final text = message(LengthUnit.cm, [('Sleeve', 58)]);
    expect(text.contains('Sleeve: 58.0 cm'), isTrue);
    expect(text.contains('Chest'), isFalse);
  });

  test('inches are used when the app shows inches', () {
    final text = message(LengthUnit.inch, [('Chest', 88.9)]);
    expect(text.contains('Units: in'), isTrue);
    expect(text.contains('Chest: 35.0 in'), isTrue);
  });
}
