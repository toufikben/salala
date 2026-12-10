import 'package:flutter/material.dart';

/// The palette, and the reason for it.
///
/// This app is used outdoors in a kennel, often with one hand and in daylight, so
/// contrast and touch size still outrank decoration. The identity is the 2026
/// rebrand: burnt orange does the structural work (selected tab, primary
/// actions), a trust blue is the one cool accent — reserved for the
/// breeding-stock chip, the single place a highlight must survive under a warm
/// photograph — and the page stays warm paper so photos sit in the screen
/// rather than on it.
///
/// The seed is orange-800 rather than the brighter orange the scheme suggests:
/// white label text on the derived primary stays readable in sun, which an
/// orange-500 primary would not. Blue is a second, explicit colour rather than
/// something derived, because a derived tertiary drifted to a purple at this
/// seed family and the chip it paints is the one warm thing on a herd of
/// photographs.
class AppColors {
  AppColors._();

  /// Burnt orange. Everything structural: app bar ink, selected tab, primary
  /// actions.
  static const Color seed = Color(0xFF9A3412);

  /// Trust blue. The accent reserved for breeding stock, and nothing else that
  /// is also a warning.
  static const Color clay = Color(0xFF2563EB);

  /// Warm paper, light scheme. Not white: a white page behind a photo makes the
  /// photo look grey, and this screen is mostly photos now.
  static const Color paper = Color(0xFFFFF7ED);

  /// Warm charcoal, dark scheme. Not black, for the same reason.
  static const Color inkPaper = Color(0xFF1C1917);

  static const Color breedingStock = Color(0xFF1B5E20);

  /// The only red in the app, and it means "late", never "wrong".
  static const Color overdue = Color(0xFFB3261E);

  static const Color placed = Color(0xFF57534E);
}

/// One corner radius for everything with a border, so a card, a photo and a field
/// look like they belong to one app.
class AppRadius {
  AppRadius._();

  /// Cards and the photograph inside them.
  static const double card = 24;

  /// A picture tile inside a card: the inner curve is tighter than the outer one
  /// so the two do not read as one shape drawn twice.
  static const double photo = 16;

  static const double field = 16;
}

ThemeData buildAppTheme(Brightness brightness) {
  final light = brightness == Brightness.light;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.seed,
        brightness: brightness,
      ).copyWith(
        // Declared rather than derived, for the reason in [AppColors.clay]: the
        // generated tertiary under this seed is a mauve, and the chip it paints is
        // the one warm thing on a herd of photographs.
        tertiary: AppColors.clay,
        onTertiary: Colors.white,
        tertiaryContainer: light
            ? const Color(0xFFEFF6FF)
            : const Color(0xFF1E3A8A),
        onTertiaryContainer: light
            ? const Color(0xFF172554)
            : const Color(0xFFDBEAFE),
        // The page. `surface` is what every screen paints behind its cards, and the
        // difference between paper and white is most of what makes a photo sit in
        // the screen rather than on it.
        surface: light ? AppColors.paper : AppColors.inkPaper,
        surfaceContainerLowest: light ? Colors.white : const Color(0xFF101113),
        surfaceContainerLow: light
            ? const Color(0xFFFFF9F2)
            : const Color(0xFF292524),
        surfaceContainer: light
            ? const Color(0xFFFBEEE0)
            : const Color(0xFF2E2A26),
        surfaceContainerHigh: light
            ? const Color(0xFFF5E3CE)
            : const Color(0xFF3B3631),
        surfaceContainerHighest: light
            ? const Color(0xFFEDD9BE)
            : const Color(0xFF4A443E),
      );

  final base = ThemeData(colorScheme: scheme, useMaterial3: true);
  final text = base.textTheme;

  return base.copyWith(
    visualDensity: VisualDensity.adaptivePlatformDensity,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      centerTitle: false,
      scrolledUnderElevation: 0,
      // The bar is the page, not a slab on top of it: a raised grey band above a
      // warm page is the single most "generated form" thing a Material app does.
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: text.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
        letterSpacing: -0.2,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      // A hairline instead of a shadow: on a phone in daylight a 1-point border
      // reads and a soft shadow does not, and the photo inside supplies the
      // depth the card would otherwise need.
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: light ? 0.7 : 0.5),
        ),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      clipBehavior: Clip.antiAlias,
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.field),
      ),
      isDense: false,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      filled: true,
      fillColor: scheme.surfaceContainerLowest,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 48),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.field),
        ),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      height: 68,
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return text.labelMedium?.copyWith(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
        );
      }),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.photo),
      ),
      side: BorderSide(color: scheme.outlineVariant),
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant.withValues(alpha: 0.6),
      space: 1,
      thickness: 1,
    ),
    listTileTheme: const ListTileThemeData(minVerticalPadding: 12),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.field),
      ),
    ),
  );
}
