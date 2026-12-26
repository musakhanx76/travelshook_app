import 'package:intl/intl.dart';

final NumberFormat _whole = NumberFormat.currency(
  locale: 'en_GB',
  symbol: '£',
  decimalDigits: 0,
);
final NumberFormat _exact = NumberFormat.currency(
  locale: 'en_GB',
  symbol: '£',
  decimalDigits: 2,
);

/// Formats pence as pounds: 38900 is "£389" and 38950 is "£389.50".
///
/// Money is held as whole pence because `double` cannot store every pound
/// value exactly.
String formatGbp(int pence) {
  return (pence % 100 == 0 ? _whole : _exact).format(pence / 100);
}

/// Whether [pence] is a price we can show.
///
/// Zero means the price is missing somewhere upstream. No trip costs £0.00, so
/// the app never shows it.
bool isKnownPrice(int? pence) => pence != null && pence > 0;
