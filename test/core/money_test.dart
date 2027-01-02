import 'package:flutter_test/flutter_test.dart';
import 'package:travelshook_app/core/format/money.dart';

void main() {
  test('whole pounds have no pence, and thousands have a comma', () {
    expect(formatGbp(38900), '£389');
    expect(formatGbp(114900), '£1,149');
  });

  test('pence are shown when there are any', () {
    expect(formatGbp(38950), '£389.50');
    expect(formatGbp(125005), '£1,250.05');
  });

  test('missing and zero prices are not known prices', () {
    expect(isKnownPrice(null), isFalse);
    expect(isKnownPrice(0), isFalse);
    expect(isKnownPrice(1), isTrue);
  });
}
