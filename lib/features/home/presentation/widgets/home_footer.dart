import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/app_theme.dart';
import 'home_layout.dart';

/// The website's five booking steps, the notes UK customers need before they
/// book, and the page's one main action.
class HomeFooter extends StatelessWidget {
  const HomeFooter({super.key, required this.onContact});

  final VoidCallback onContact;

  static const _steps = [
    ('Explore packages', 'Find a trip here and note what you like about it.'),
    ('Contact our team', 'Tell us your dates, airport and who is travelling.'),
    ('Receive a quotation', 'We send you a price for your exact trip.'),
    ('Confirm your booking', 'Nothing is booked until you say yes.'),
    ('Prepare for your trip', 'Check your documents and travel details.'),
  ];

  static const _notes = [
    'Prices are a guide. They are per person, based on two adults sharing, '
        'and can change until your booking is confirmed.',
    'Not every trip has the same financial protection. Ask us whether ATOL '
        'protection covers yours before you pay.',
    'Check the FCDO travel advice and entry rules for your destination before '
        'you book.',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return ColoredBox(
      color: theme.colorScheme.card,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          homeGutter(context),
          AppSpacing.xl,
          homeGutter(context),
          AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Heading('Simple booking process'),
            const SizedBox(height: AppSpacing.lg),
            for (final (index, (title, detail)) in _steps.indexed)
              _Step(number: index + 1, title: title, detail: detail),
            const SizedBox(height: AppSpacing.sm),
            ShadButton(
              onPressed: onContact,
              child: const Text('Contact our team'),
            ),
            const SizedBox(height: AppSpacing.xxl),
            const _Heading('Before you book'),
            const SizedBox(height: AppSpacing.sm),
            for (final note in _notes)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Text(note, style: theme.textTheme.muted),
              ),
          ],
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(text, style: ShadTheme.of(context).textTheme.h3),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.number,
    required this.title,
    required this.detail,
  });

  final int number;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: MediaQuery.textScalerOf(context).scale(AppSpacing.xl),
              child: Text(
                '$number',
                style: theme.textTheme.h4.copyWith(
                  color: theme.colorScheme.link,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.h4),
                  Text(detail, style: theme.textTheme.muted),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
