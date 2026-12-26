import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/format/money.dart';

/// "From £389 pp", or "Price to be confirmed" when there is no price.
///
/// Every price in the app goes through here, so none can show as £0.00.
class PriceText extends StatelessWidget {
  const PriceText({
    super.key,
    required this.pence,
    this.prefix = 'From',
    this.suffix = 'pp',
    this.color,
  });

  final int? pence;
  final String prefix;

  /// What the price is for. "pp" is read out as "per person".
  final String suffix;

  /// One colour for all of the text, for use on a coloured background.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context).textTheme;
    final small = theme.muted.copyWith(color: color);
    final large = theme.h4.copyWith(color: color);
    final pence = this.pence;
    if (pence == null || !isKnownPrice(pence)) {
      return Text('Price to be confirmed', style: small);
    }
    final price = formatGbp(pence);
    return Text.rich(
      TextSpan(
        style: small,
        children: [
          if (prefix.isNotEmpty) TextSpan(text: '$prefix '),
          TextSpan(text: price, style: large),
          if (suffix.isNotEmpty) TextSpan(text: ' $suffix'),
        ],
      ),
      // "pp" would be read out as two letters.
      semanticsLabel: '$prefix $price ${suffix == 'pp' ? 'per person' : suffix}'
          .trim(),
    );
  }
}
