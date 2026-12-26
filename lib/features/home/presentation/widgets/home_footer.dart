import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../home_providers.dart';
import 'home_layout.dart';

/// The website's five booking steps, the page's main action, and notes to read
/// before booking.
class HomeFooter extends ConsumerWidget {
  const HomeFooter({super.key, required this.onContact});

  final VoidCallback onContact;

  static const _steps = [
    ('Explore packages', 'Find a trip here and note what you like about it.'),
    ('Contact our team', 'Tell us your dates, airport and who is travelling.'),
    ('Receive a quotation', 'We send you a price for your exact trip.'),
    ('Confirm your booking', 'Nothing is booked until you say yes.'),
    ('Prepare for your trip', 'Check your documents and travel details.'),
  ];

  /// Not approved by the company. Hidden unless [showDraftNoticesProvider] is
  /// on, and labelled as a draft when shown.
  static const _draftNotes = [
    'Prices are a guide. They are per person, based on two adults sharing, '
        'and can change until your booking is confirmed.',
    'Not every trip has the same financial protection. Ask us whether ATOL '
        'protection covers yours before you pay.',
    'Check the FCDO travel advice and entry rules for your destination before '
        'you book.',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ShadTheme.of(context);
    final showDraft = ref.watch(showDraftNoticesProvider);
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
            Text(
              'This is a preview. All trips and prices are examples.',
              style: theme.textTheme.muted,
            ),
            if (showDraft) ...[
              const SizedBox(height: AppSpacing.md),
              Text('Draft wording, not approved', style: theme.textTheme.small),
              const SizedBox(height: AppSpacing.xs),
              for (final note in _draftNotes)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Text(note, style: theme.textTheme.muted),
                ),
            ],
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
