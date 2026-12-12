import 'package:flutter_test/flutter_test.dart';
import 'package:naap/utils/length_units.dart';

void main() {
  test('cm values show one decimal place', () {
    expect(LengthUnits.format(94.5, LengthUnit.cm), '94.5 cm');
    expect(LengthUnits.format(80, LengthUnit.cm), '80.0 cm');
  });

  test('inches have one decimal place', () {
    expect(LengthUnits.format(2.54, LengthUnit.inch), '1.0 in');
    expect(LengthUnits.format(94.5, LengthUnit.inch), '37.2 in');
  });

  test('switching back gives the original cm exactly', () {
    for (var cm = 30.0; cm <= 170.0; cm += 0.5) {
      final shown = LengthUnits.number(cm, LengthUnit.inch);
      final back = LengthUnits.parse(shown, LengthUnit.inch, originalCm: cm);
      expect(back, cm, reason: '$cm cm came back as $back');
    }
  });

  test('a new value in inches is saved in cm', () {
    expect(LengthUnits.parse('40', LengthUnit.inch, originalCm: 94.5), 101.6);
    expect(LengthUnits.parse('96,5', LengthUnit.cm), 96.5);
  });

  test('text that is not a number gives null', () {
    expect(LengthUnits.parse('abc', LengthUnit.cm), isNull);
    expect(LengthUnits.parse('', LengthUnit.inch), isNull);
  });
}
