import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'core/theme/app_theme.dart';
import 'features/home/domain/home_link.dart';
import 'features/home/presentation/home_screen.dart';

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
        builder: (context) =>
            HomeScreen(onOpen: (link) => _openPlaceholder(context, link)),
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
}
