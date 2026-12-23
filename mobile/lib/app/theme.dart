import 'package:flutter/material.dart';

/// Central brand and WCAG AA verified semantic color tokens for light and dark modes.
class AppTheme {
  AppTheme._();

  // Brand palette (Stone + Graphite + Lime)
  static const Color stone = Color(0xFFF1EFE7);
  static const Color graphite = Color(0xFF2B2B2B);
  static const Color lime = Color(0xFFD0F04A);

  // Dark surfaces
  static const Color darkBackground = Color(0xFF171816);
  static const Color darkSurface = Color(0xFF222421);
  static const Color darkSurfaceAlt = Color(0xFF2C2F2B);

  // Muted text (6.58:1 on stone, 7.58:1 on white; 8.77:1 on darkBackground)
  static const Color mutedLight = Color(0xFF555450);
  static const Color mutedDark = Color(0xFFB8B6AE);

  static const Color background = stone;
  static const Color foreground = graphite;
  static const Color accent = lime;

  // Light semantic tokens (all >= 5.85:1 on white and 12% tinted pills)
  static const Color severityLow = Color(0xFF256038);
  static const Color severityMedium = Color(0xFF665200);
  static const Color severityHigh = Color(0xFF8F430F);
  static const Color severityCritical = Color(0xFFA61C1C);

  static const Color priorityLow = severityLow;
  static const Color priorityMedium = severityMedium;
  static const Color priorityHigh = severityHigh;
  static const Color priorityCritical = severityCritical;

  static const Color statusPendingReview = Color(0xFF574F40);
  static const Color statusVerified = Color(0xFF524680);
  static const Color statusAssigned = Color(0xFF1F5480);
  static const Color statusInProgress = Color(0xFF1F5480);
  static const Color statusCompleted = Color(0xFF256038);
  static const Color statusRejectedDuplicate = Color(0xFFA61C1C);

  // Dark semantic tokens (all >= 6.53:1 on darkSurface)
  static const Color severityLowDark = Color(0xFF81C784);
  static const Color severityMediumDark = Color(0xFFFFE082);
  static const Color severityHighDark = Color(0xFFFFB74D);
  static const Color severityCriticalDark = Color(0xFFFF8A80);

  static const Color statusPendingReviewDark = Color(0xFFC9C2B2);
  static const Color statusVerifiedDark = Color(0xFFB39DDB);
  static const Color statusAssignedDark = Color(0xFF64B5F6);
  static const Color statusInProgressDark = Color(0xFF64B5F6);
  static const Color statusCompletedDark = Color(0xFF81C784);
  static const Color statusRejectedDuplicateDark = Color(0xFFFF8A80);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color mutedText(BuildContext context) =>
      isDark(context) ? mutedDark : mutedLight;

  static Color surfaceCard(BuildContext context) =>
      isDark(context) ? darkSurface : Colors.white;

  static Color surfaceSubtle(BuildContext context) =>
      isDark(context) ? darkSurfaceAlt : const Color(0xFFE9E6DC);

  static Color dangerColor(BuildContext context) =>
      isDark(context) ? severityCriticalDark : severityCritical;

  static ThemeData get lightTheme {
    final scheme = ColorScheme.fromSeed(
      seedColor: lime,
      brightness: Brightness.light,
      surface: stone,
      primary: graphite,
      onPrimary: stone,
      secondary: lime,
      onSecondary: graphite,
      onSurface: graphite,
      error: severityCritical,
      onError: Colors.white,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: stone,
      appBarTheme: const AppBarTheme(
        backgroundColor: graphite,
        foregroundColor: stone,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: graphite.withValues(alpha: 0.12)),
        ),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: stone,
        selectedIconTheme: IconThemeData(color: graphite),
        unselectedIconTheme: IconThemeData(color: mutedLight),
        selectedLabelTextStyle: TextStyle(
          color: graphite,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
        unselectedLabelTextStyle: TextStyle(
          color: mutedLight,
          fontWeight: FontWeight.w500,
          fontSize: 12,
        ),
        indicatorColor: lime,
        labelType: NavigationRailLabelType.all,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: graphite,
        indicatorColor: lime,
        labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
              color: states.contains(WidgetState.selected) ? lime : stone,
              fontSize: 11.5,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w700
                  : FontWeight.w500,
            )),
        iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
              color: states.contains(WidgetState.selected) ? graphite : stone,
            )),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: lime,
          foregroundColor: graphite,
          minimumSize: const Size(48, 48),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: graphite,
          minimumSize: const Size(48, 48),
          side: BorderSide(color: graphite.withValues(alpha: 0.35)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: graphite,
          minimumSize: const Size(48, 44),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: graphite.withValues(alpha: 0.32)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: graphite, width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: stone,
        selectedColor: lime,
        labelStyle: const TextStyle(color: graphite),
        side: BorderSide(color: graphite.withValues(alpha: 0.22)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      dividerColor: graphite.withValues(alpha: 0.16),
      textTheme: ThemeData.light().textTheme.apply(
            bodyColor: graphite,
            displayColor: graphite,
          ),
    );
  }

  static ThemeData get darkTheme {
    final scheme = ColorScheme.fromSeed(
      seedColor: lime,
      brightness: Brightness.dark,
      surface: darkSurface,
      primary: lime,
      onPrimary: darkBackground,
      secondary: lime,
      onSecondary: darkBackground,
      onSurface: stone,
      error: severityCriticalDark,
      onError: darkBackground,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: darkBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: darkSurface,
        foregroundColor: stone,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: stone.withValues(alpha: 0.14)),
        ),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: darkSurface,
        selectedIconTheme: IconThemeData(color: darkBackground),
        unselectedIconTheme: IconThemeData(color: mutedDark),
        selectedLabelTextStyle: TextStyle(
          color: lime,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
        unselectedLabelTextStyle: TextStyle(
          color: mutedDark,
          fontWeight: FontWeight.w500,
          fontSize: 12,
        ),
        indicatorColor: lime,
        labelType: NavigationRailLabelType.all,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: darkSurface,
        indicatorColor: lime,
        labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
              color: states.contains(WidgetState.selected) ? lime : stone,
              fontSize: 11.5,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w700
                  : FontWeight.w500,
            )),
        iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
              color:
                  states.contains(WidgetState.selected) ? darkBackground : stone,
            )),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: lime,
          foregroundColor: darkBackground,
          minimumSize: const Size(48, 48),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: stone,
          minimumSize: const Size(48, 48),
          side: BorderSide(color: stone.withValues(alpha: 0.35)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: lime,
          minimumSize: const Size(48, 44),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSurfaceAlt,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: stone.withValues(alpha: 0.28)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: lime, width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: darkSurfaceAlt,
        selectedColor: lime,
        labelStyle: const TextStyle(color: stone),
        secondaryLabelStyle: const TextStyle(color: darkBackground),
        side: BorderSide(color: stone.withValues(alpha: 0.2)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      dividerColor: stone.withValues(alpha: 0.16),
      textTheme: ThemeData.dark().textTheme.apply(
            bodyColor: stone,
            displayColor: stone,
          ),
    );
  }

  static Color severityColor(String severity, {bool dark = false}) =>
      switch (severity.toLowerCase()) {
        'low' => dark ? severityLowDark : severityLow,
        'medium' => dark ? severityMediumDark : severityMedium,
        'high' => dark ? severityHighDark : severityHigh,
        'critical' => dark ? severityCriticalDark : severityCritical,
        _ => dark ? stone : graphite,
      };

  static Color priorityColor(String priority, {bool dark = false}) =>
      severityColor(priority, dark: dark);

  static Color statusColor(String status, {bool dark = false}) =>
      switch (status.toLowerCase()) {
        'pending_review' ||
        'pending review' ||
        'submitted' =>
          dark ? statusPendingReviewDark : statusPendingReview,
        'verified' => dark ? statusVerifiedDark : statusVerified,
        'assigned' => dark ? statusAssignedDark : statusAssigned,
        'in_progress' ||
        'in progress' =>
          dark ? statusInProgressDark : statusInProgress,
        'completed' => dark ? statusCompletedDark : statusCompleted,
        'rejected_duplicate' ||
        'rejected' ||
        'duplicate' =>
          dark ? statusRejectedDuplicateDark : statusRejectedDuplicate,
        _ => dark ? stone : graphite,
      };
}
