import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/format/money.dart';

/// "From £389 pp", or "Price to be confirmed" when there is no price.
class PriceText extends StatelessWidget {
  const PriceText({super.key, required this.pence, this.prefix = 'From'});

  final int? pence;
  final String prefix;

  @override
  Widget build(BuildContext context) {
    final text = ShadTheme.of(context).textTheme;
    final pence = this.pence;
    if (pence == null || !isKnownPrice(pence)) {
      return Text('Price to be confirmed', style: text.muted);
    }
    final price = formatGbp(pence);
    return Text.rich(
      TextSpan(
        style: text.muted,
        children: [
          if (prefix.isNotEmpty) TextSpan(text: '$prefix '),
          TextSpan(text: price, style: text.h4),
          const TextSpan(text: ' pp'),
        ],
      ),
      // "pp" would be read out as two letters.
      semanticsLabel: '$prefix $price per person'.trim(),
    );
  }
}
