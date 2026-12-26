import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'core/theme/app_theme.dart';
import 'features/home/domain/home_link.dart';
import 'features/home/domain/package_builder.dart';
import 'features/shell/presentation/app_shell.dart';

void main() {
  runApp(const ProviderScope(child: TravelShookApp()));
}

class TravelShookApp extends StatelessWidget {
  const TravelShookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ShadApp(
      title: 'TravelShook',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      // The Builder gives a context below ShadApp, which is where toasts live.
      home: Builder(
        builder: (context) => AppShell(
          onOpen: (link) => _openPlaceholder(context, link),
          onInquiry: (draft) => _inquiryPlaceholder(context, draft),
        ),
      ),
    );
  }

  /// Stands in for navigation until the other pages exist. Replace the body
  /// with a router call that uses `link.path`, or a `switch` over [HomeLink].
  static void _openPlaceholder(BuildContext context, HomeLink link) {
    ShadToaster.of(context).show(
      ShadToast(
        title: const Text("This page isn't ready yet"),
        description: Text(link.path),
      ),
    );
  }

  /// Stands in for sending. It must not claim that anything was sent.
  static void _inquiryPlaceholder(
    BuildContext context,
    PackageInquiryDraft draft,
  ) {
    ShadToaster.of(context).show(
      ShadToast(
        title: const Text('Inquiry not sent'),
        description: Text(
          'Your ${draft.tripType.label.toLowerCase()} is ready, but this '
          "preview can't send it yet.",
        ),
      ),
    );
  }
}
