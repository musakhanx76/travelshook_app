import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/app_theme.dart';
import 'home_layout.dart';

/// The search box. It stays at the top of the page while the rest scrolls.
class HomeSearchBar extends StatelessWidget {
  const HomeSearchBar({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.isSearching,
    required this.onChanged,
    required this.onClose,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isSearching;
  final ValueChanged<String> onChanged;
  final VoidCallback onClose;

  static const String hint = 'Search a place or package';

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.background,
        border: Border(bottom: BorderSide(color: theme.colorScheme.hairline)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: homeGutter(context),
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                label: hint,
                child: ShadInput(
                  controller: controller,
                  focusNode: focusNode,
                  onChanged: onChanged,
                  autocorrect: false,
                  textInputAction: TextInputAction.search,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  constraints: const BoxConstraints(
                    minHeight: AppSpacing.tapTarget,
                  ),
                  crossAxisAlignment: CrossAxisAlignment.center,
                  leading: Icon(
                    LucideIcons.search,
                    size: 20,
                    color: theme.colorScheme.mutedForeground,
                  ),
                  placeholder: const ExcludeSemantics(child: Text(hint)),
                ),
              ),
            ),
            if (isSearching) ...[
              const SizedBox(width: AppSpacing.sm),
              IconButton(
                onPressed: onClose,
                tooltip: 'Close search',
                color: theme.colorScheme.foreground,
                constraints: const BoxConstraints.tightFor(
                  width: AppSpacing.tapTarget,
                  height: AppSpacing.tapTarget,
                ),
                icon: const Icon(LucideIcons.x, size: 24),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
