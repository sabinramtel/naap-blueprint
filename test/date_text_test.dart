import 'package:flutter_test/flutter_test.dart';
import 'package:naap/utils/date_text.dart';

void main() {
  test('slashes are added while typing', () {
    expect(DateText.format('1'), '1');
    expect(DateText.format('14'), '14');
    expect(DateText.format('140'), '14/0');
    expect(DateText.format('1401'), '14/01');
    expect(DateText.format('14012'), '14/01/2');
    expect(DateText.format('14012005'), '14/01/2005');
  });

  test('extra digits and other characters are dropped', () {
    expect(DateText.format('140120059'), '14/01/2005');
    expect(DateText.format('14-01-2005'), '14/01/2005');
    expect(DateText.format('14/01/2005'), '14/01/2005');
  });

  test('a full date is read as day, month, year', () {
    expect(DateText.parse('14/01/2005'), DateTime(2005, 1, 14));
    expect(DateText.parse('29/02/2004'), DateTime(2004, 2, 29));
  });

  test('dates that do not exist are refused', () {
    expect(DateText.parse('31/02/2005'), isNull);
    expect(DateText.parse('29/02/2005'), isNull);
    expect(DateText.parse('00/01/2005'), isNull);
    expect(DateText.parse('14/13/2005'), isNull);
    expect(DateText.parse('14/01/20'), isNull);
  });

  test('a saved date is shown the same way it is typed', () {
    expect(DateText.show(DateTime(2005, 1, 4)), '04/01/2005');
    expect(DateText.parse(DateText.show(DateTime(1999, 12, 31))), DateTime(1999, 12, 31));
  });
}
