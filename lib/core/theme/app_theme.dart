import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Spacing steps from docs/DESIGN.md. Use these instead of raw numbers.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Smallest height and width for anything that can be tapped.
  static const double tapTarget = 48;
}

/// Corner radii from docs/DESIGN.md.
abstract final class AppRadius {
  static const BorderRadius card = BorderRadius.all(Radius.circular(12));
  static const BorderRadius control = BorderRadius.all(Radius.circular(8));
}

/// Flat colours for the drawn scenery. They stay the same in light and dark
/// mode, because a picture does not change with the theme.
abstract final class ArtworkColors {
  static const Color night = Color(0xFF0B3A55);
  static const Color nightRaised = Color(0xFF14506F);
  static const Color deepBlue = Color(0xFF0070A1);
  static const Color haze = Color(0xFF8CC3D9);
  static const Color daySky = Color(0xFFD5EAF2);
  static const Color sand = Color(0xFFF6E3C5);
  static const Color clay = Color(0xFFC96F2B);
  static const Color sun = Color(0xFFF7931E);
  static const Color snow = Color(0xFFFFFFFF);
}

/// Colours that `ShadColorScheme` has no field for.
extension AppColors on ShadColorScheme {
  /// Links and "see all" actions.
  Color get link => custom['link']!;

  /// Good news, such as a saving. Always paired with words.
  Color get success => custom['success']!;

  /// Thin lines between rows and around cards. Decorative, so it is lighter
  /// than [border], which has to be visible around inputs.
  Color get hairline => custom['hairline']!;

  /// The hero panel and the strip behind the status bar.
  Color get hero => custom['hero']!;

  /// Text and icons on [hero].
  Color get onHero => custom['onHero']!;
}

abstract final class AppTheme {
  static final ShadThemeData light = _build(
    Brightness.light,
    const ShadColorScheme(
      background: Color(0xFFFFFFFF),
      foreground: Color(0xFF0F172A),
      card: Color(0xFFF8FAFC),
      cardForeground: Color(0xFF0F172A),
      popover: Color(0xFFFFFFFF),
      popoverForeground: Color(0xFF0F172A),
      primary: Color(0xFFF7931E),
      primaryForeground: Color(0xFF0F172A),
      secondary: Color(0xFFF1F5F9),
      secondaryForeground: Color(0xFF0F172A),
      muted: Color(0xFFE8EDF2),
      mutedForeground: Color(0xFF475569),
      accent: Color(0xFFF1F5F9),
      accentForeground: Color(0xFF0F172A),
      destructive: Color(0xFFB91C1C),
      destructiveForeground: Color(0xFFFFFFFF),
      border: Color(0xFF64748B),
      input: Color(0xFF64748B),
      ring: Color(0xFFF7931E),
      selection: Color(0xFFFBD3A3),
      custom: {
        'link': Color(0xFF0070A1),
        'success': Color(0xFF166534),
        'hairline': Color(0xFFDCE3EA),
        'hero': ArtworkColors.night,
        'onHero': Color(0xFFFFFFFF),
      },
    ),
  );

  static final ShadThemeData dark = _build(
    Brightness.dark,
    const ShadColorScheme(
      background: Color(0xFF01080C),
      foreground: Color(0xFFFFFFFF),
      card: Color(0xFF0F1A20),
      cardForeground: Color(0xFFFFFFFF),
      popover: Color(0xFF0F1A20),
      popoverForeground: Color(0xFFFFFFFF),
      primary: Color(0xFFF7931E),
      primaryForeground: Color(0xFF0F172A),
      secondary: Color(0xFF17252D),
      secondaryForeground: Color(0xFFFFFFFF),
      muted: Color(0xFF1B2A33),
      mutedForeground: Color(0xFF94A3B8),
      accent: Color(0xFF17252D),
      accentForeground: Color(0xFFFFFFFF),
      destructive: Color(0xFFFCA5A5),
      destructiveForeground: Color(0xFF0F172A),
      border: Color(0xFF64748B),
      input: Color(0xFF64748B),
      ring: Color(0xFFF7931E),
      selection: Color(0xFF7A4A12),
      custom: {
        'link': Color(0xFF2FA8DF),
        'success': Color(0xFF86EFAC),
        'hairline': Color(0xFF24343E),
        'hero': ArtworkColors.night,
        'onHero': Color(0xFFFFFFFF),
      },
    ),
  );

  static ShadThemeData _build(Brightness brightness, ShadColorScheme colors) {
    return ShadThemeData(
      brightness: brightness,
      colorScheme: colors,
      radius: AppRadius.control,
      textTheme: _textTheme(colors),
      // The default is orange text, which is too pale to read on white.
      outlineButtonTheme: ShadButtonTheme(foregroundColor: colors.foreground),
      buttonSizesTheme: const ShadButtonSizesTheme(
        regular: ShadButtonSizeTheme(
          height: AppSpacing.tapTarget,
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        ),
      ),
    );
  }

  /// How the names in docs/DESIGN.md map to `ShadTextTheme`:
  /// display -> h1Large, title.large -> h3, title.medium -> h4, body -> p,
  /// body.small -> muted, label -> small.
  static ShadTextTheme _textTheme(ShadColorScheme colors) {
    final ink = colors.foreground;
    return ShadTextTheme(
      family: _body,
      h1Large: _style(_heading, 32, 38, FontWeight.w600, ink),
      h3: _style(_heading, 24, 32, FontWeight.w600, ink),
      h4: _style(_heading, 18, 26, FontWeight.w600, ink),
      p: _style(_body, 16, 24, FontWeight.w400, ink),
      muted: _style(_body, 14, 20, FontWeight.w400, colors.mutedForeground),
      small: _style(_body, 14, 20, FontWeight.w600, ink),
    );
  }

  static const String _heading = 'Jost';
  static const String _body = 'PlusJakartaSans';

  static TextStyle _style(
    String family,
    double size,
    double lineHeight,
    FontWeight weight,
    Color color,
  ) {
    return TextStyle(
      fontFamily: family,
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
      // Both fonts are variable fonts: one file that holds every weight.
      fontVariations: [FontVariation.weight(weight.value.toDouble())],
      color: color,
    );
  }
}
