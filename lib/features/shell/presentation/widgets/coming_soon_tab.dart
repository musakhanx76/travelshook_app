import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../shell_tab.dart';

/// Fills a tab whose page has not been built yet.
class ComingSoonTab extends StatelessWidget {
  const ComingSoonTab({super.key, required this.tab, required this.onGoHome});

  final ShellTab tab;
  final VoidCallback onGoHome;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            children: [
              Icon(
                tab.icon,
                size: 32,
                color: theme.colorScheme.mutedForeground,
              ),
              const SizedBox(height: AppSpacing.lg),
              Semantics(
                header: true,
                child: Text(
                  tab.label,
                  style: theme.textTheme.h3,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                "This page isn't ready yet. You can find our featured trips "
                'on Home.',
                style: theme.textTheme.p.copyWith(
                  color: theme.colorScheme.mutedForeground,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              ShadButton.outline(
                onPressed: onGoHome,
                child: const Text('Back to Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
