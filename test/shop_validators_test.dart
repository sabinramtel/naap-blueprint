import 'package:flutter_test/flutter_test.dart';
import 'package:naap/utils/shop_validators.dart';

void main() {
  test('PAN must be exactly 9 digits', () {
    expect(ShopValidators.pan('123456789'), isNull);
    expect(ShopValidators.pan(' 123456789 '), isNull);
    expect(ShopValidators.pan('12345678'), isNotNull);
    expect(ShopValidators.pan('1234567890'), isNotNull);
    expect(ShopValidators.pan('12345678a'), isNotNull);
    expect(ShopValidators.pan(null), isNotNull);
  });

  test('phone is a 10 digit Nepali mobile number', () {
    expect(ShopValidators.phone('9841234567'), isNull);
    expect(ShopValidators.phone('9761234567'), isNull);
    expect(ShopValidators.phone('9612345678'), isNotNull);
    expect(ShopValidators.phone('984123456'), isNotNull);
    expect(ShopValidators.phone('98412345a7'), isNotNull);
  });

  test('store name and address need some text', () {
    expect(ShopValidators.storeName('Arnab Designs'), isNull);
    expect(ShopValidators.storeName(' '), isNotNull);
    expect(ShopValidators.address('Patan, Lalitpur'), isNull);
    expect(ShopValidators.address(''), isNotNull);
  });
}
