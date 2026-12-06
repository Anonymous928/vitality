import 'package:flutter/material.dart';

/// Calm sage-teal palette (PRD §7.2): muted like Clue/Visible, never
/// clinical red or "sexy". One hue family; contrast ratios are WCAG 2.x
/// against the surface each colour is used on.
abstract final class Palette {
  // Light
  /// Brand and active accent. 5.3:1 on [mist], 5.5:1 under white text.
  static const deepTeal = Color(0xFF0F766E);

  /// Header and navigation bar surface.
  static const mist = Color(0xFFF0FDFA);

  /// Active nav pill, badges, icon halos. [deepTeal] on it: 4.9:1.
  static const paleTeal = Color(0xFFCCFBF1);

  /// Hairline borders and dividers.
  static const divider = Color(0xFFCBE5E0);

  /// Secondary text and inactive icons. 5.6:1 on [mist].
  static const mutedTeal = Color(0xFF4B6B68);

  // Dark (the default theme, for fog days): the same family, inverted.
  /// 11.6:1 on [mistDark], 6.4:1 on [paleTealDark].
  static const deepTealDark = Color(0xFF5EEAD4);
  static const onDeepTealDark = Color(0xFF042F2E);
  static const mistDark = Color(0xFF0B1F1D);
  static const paleTealDark = Color(0xFF134E4A);
  static const dividerDark = Color(0xFF1E3B38);

  /// 8.1:1 on [mistDark].
  static const mutedTealDark = Color(0xFF9BB8B4);
}

/// Brand tokens for the header, navigation bar and brand accents. Read with
/// `BrandColors.of(context)`.
@immutable
class BrandColors extends ThemeExtension<BrandColors> {
  const BrandColors({
    required this.accent,
    required this.onAccent,
    required this.barSurface,
    required this.activePill,
    required this.border,
    required this.muted,
  });

  final Color accent;
  final Color onAccent;
  final Color barSurface;
  final Color activePill;
  final Color border;
  final Color muted;

  static const light = BrandColors(
    accent: Palette.deepTeal,
    onAccent: Colors.white,
    barSurface: Palette.mist,
    activePill: Palette.paleTeal,
    border: Palette.divider,
    muted: Palette.mutedTeal,
  );

  static const dark = BrandColors(
    accent: Palette.deepTealDark,
    onAccent: Palette.onDeepTealDark,
    barSurface: Palette.mistDark,
    activePill: Palette.paleTealDark,
    border: Palette.dividerDark,
    muted: Palette.mutedTealDark,
  );

  /// With wallpaper colour on, the bars follow the dynamic scheme instead.
  factory BrandColors.fromScheme(ColorScheme s) => BrandColors(
    accent: s.primary,
    onAccent: s.onPrimary,
    barSurface: s.surfaceContainer,
    activePill: s.secondaryContainer,
    border: s.outlineVariant,
    muted: s.onSurfaceVariant,
  );

  static BrandColors of(BuildContext context) =>
      Theme.of(context).extension<BrandColors>() ??
      (Theme.of(context).brightness == Brightness.dark ? dark : light);

  @override
  BrandColors copyWith({
    Color? accent,
    Color? onAccent,
    Color? barSurface,
    Color? activePill,
    Color? border,
    Color? muted,
  }) => BrandColors(
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    barSurface: barSurface ?? this.barSurface,
    activePill: activePill ?? this.activePill,
    border: border ?? this.border,
    muted: muted ?? this.muted,
  );

  @override
  BrandColors lerp(BrandColors? other, double t) {
    if (other == null) return this;
    return BrandColors(
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      barSurface: Color.lerp(barSurface, other.barSurface, t)!,
      activePill: Color.lerp(activePill, other.activePill, t)!,
      border: Color.lerp(border, other.border, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
    );
  }
}

/// [seed] is the wallpaper accent when dynamic colour is on.
ThemeData buildTheme(Brightness brightness, {Color? seed}) {
  final isDark = brightness == Brightness.dark;
  var scheme = ColorScheme.fromSeed(
    seedColor: seed ?? Palette.deepTeal,
    brightness: brightness,
  );
  final BrandColors brand;
  if (seed != null) {
    brand = BrandColors.fromScheme(scheme);
  } else {
    brand = isDark ? BrandColors.dark : BrandColors.light;
    // Pin the exact brand teal so buttons and the bars share one accent.
    scheme = scheme.copyWith(primary: brand.accent, onPrimary: brand.onAccent);
  }

  WidgetStateProperty<T> bySelection<T>(T selected, T idle) =>
      WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? selected : idle,
      );

  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    // System Roboto: no font bundling or downloading.
    visualDensity: VisualDensity.standard,
    extensions: [brand],
    // Light, flat header: tinted surface and a hairline, no scroll shadow.
    appBarTheme: AppBarTheme(
      backgroundColor: brand.barSurface,
      foregroundColor: brand.accent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      shape: Border(bottom: BorderSide(color: brand.border)),
      iconTheme: IconThemeData(color: brand.accent),
      actionsIconTheme: IconThemeData(color: brand.muted),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: brand.barSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: brand.activePill,
      iconTheme: bySelection(
        IconThemeData(color: brand.accent),
        IconThemeData(color: brand.muted),
      ),
      labelTextStyle: bySelection(
        TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: brand.accent,
        ),
        TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: brand.muted,
        ),
      ),
    ),
    badgeTheme: BadgeThemeData(
      backgroundColor: brand.accent,
      textColor: brand.onAccent,
    ),
    // Faster than the default zoom transition on low-end devices.
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder()},
    ),
  );
}
