import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/presentation/auth_page.dart';
import 'features/home/domain/home_link.dart';
import 'features/home/domain/package_builder.dart';
import 'features/shell/presentation/app_shell.dart';

void main() {
  runApp(const ProviderScope(child: TravelshookApp()));
}

class TravelshookApp extends StatelessWidget {
  const TravelshookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ShadApp(
      title: 'Travelshook',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      // The Builder gives a context below ShadApp, which is where toasts live.
      home: Builder(
        builder: (context) => AppShell(
          onOpen: (link) => _open(context, link),
          onInquiry: (draft) => _inquiryPlaceholder(context, draft),
        ),
      ),
    );
  }

  static void _open(BuildContext context, HomeLink link) {
    if (link is SignInLink) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              AuthPage(onContact: () => _open(context, const ContactLink())),
        ),
      );
      return;
    }
    // Stands in for navigation until the other pages exist.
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
