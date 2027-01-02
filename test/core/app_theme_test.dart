import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:travelshook_app/core/theme/app_theme.dart';

/// WCAG contrast ratio, from 1 (same colour) to 21 (black on white).
double _contrast(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

void main() {
  // Checked from the colour values. Flutter's own contrast check measures
  // rendered pixels and gives wrong answers for small, thin text.
  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    test('$name text colours are readable on their backgrounds', () {
      final ShadColorScheme c = theme.colorScheme;
      final pairs = {
        'text on page': (c.foreground, c.background),
        'text on surface': (c.foreground, c.card),
        'muted on page': (c.mutedForeground, c.background),
        'muted on surface': (c.mutedForeground, c.card),
        'link on page': (c.link, c.background),
        'link on surface': (c.link, c.card),
        'success on page': (c.success, c.background),
        'hero text': (c.onHero, c.hero),
        'primary button': (c.primaryForeground, c.primary),
        'outline button': (
          theme.outlineButtonTheme.foregroundColor!,
          c.background,
        ),
      };
      for (final MapEntry(:key, value: (text, back)) in pairs.entries) {
        expect(_contrast(text, back), greaterThanOrEqualTo(4.5), reason: key);
      }
      // Input borders only need 3.
      expect(_contrast(c.border, c.background), greaterThanOrEqualTo(3));
    });
  }
}
