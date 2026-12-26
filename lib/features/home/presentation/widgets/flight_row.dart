import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/home_models.dart';
import 'home_layout.dart';
import 'home_tappable.dart';
import 'price_text.dart';

/// One fare in "Flights from the UK". Text only, so prices are quick to scan.
class FlightRow extends StatelessWidget {
  const FlightRow({super.key, required this.fare, required this.onTap});

  final FlightFare fare;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = ShadTheme.of(context).textTheme;
    final route = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(fare.destination, style: text.h4),
        Text('Return from ${fare.origin}', style: text.muted),
      ],
    );
    final price = PriceText(pence: fare.returnPence);
    return HomeTappable(
      onTap: onTap,
      shape: const RoundedRectangleBorder(),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: homeGutter(context),
          vertical: AppSpacing.md,
        ),
        child: usesLargeText(context)
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [route, price],
              )
            : Row(
                children: [
                  Expanded(child: route),
                  const SizedBox(width: AppSpacing.lg),
                  price,
                ],
              ),
      ),
    );
  }
}
