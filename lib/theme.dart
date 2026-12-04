import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'ui/design/order_status_colors.dart';
import 'widgets/app_spacing.dart';

/// Central place for the app's light and dark themes.
///
/// Light: white page/app bars, soft grey-blue cards, blue accents, dark text.
/// Dark: neutral dark page and surfaces, light blue accents, near-white text.
/// All colours flow through [ColorScheme] so widgets stay theme-aware.
class AppTheme {
  const AppTheme._();

  // New palette.
  static const Color blue = Color(0xFF2457C5);
  static const Color lightBlue = Color(0xFF6D93E8);
  static const Color white = Color(0xFFFFFFFF);
  static const Color card = Color(0xFFF4F6FA);
  static const Color cardShade = Color(0xFFE5EAF3);
  static const Color fieldBorder = Color(0xFFD5DBE5);
  static const Color ink = Color(0xFF1F2937);
  static const Color muted = Color(0xFF6B7280);
  static const Color darkBackground = Color(0xFF111827);
  static const Color darkSurface = Color(0xFF1F2937);
  static const Color nearWhite = Color(0xFFF9FAFB);
  static const Color darkMuted = Color(0xFFCBD5E1);
  static const Color softBorderDark = Color(0xFF374151);

  /// Tick/selection colours shared by checkboxes, radios and selected chips.
  static const Color uncheckedBoxBorder = Color(0xFF9AA3B2);
  static const Color selectedChipTint = Color(0xFFE3EBFA);
  static const Color segmentedTrack = Color(0xFFE6EAF1);
  static const Color heroPlaceholder = Color(0xFFD9E4F7);
  static const Color hairline = Color(0xFFDDE2EA);

  /// Skeleton bone colours (light and dark), kept in the palette so widgets
  /// never hardcode them.
  static const Color skeletonBaseLight = Color(0xFFE3E8F0);
  static const Color skeletonHighlightLight = Color(0xFFF3F5FA);
  static const Color skeletonBaseDark = Color(0xFF2B3646);
  static const Color skeletonHighlightDark = Color(0xFF374357);

  static ThemeData get light => _buildTheme(Brightness.light);
  static ThemeData get dark => _buildTheme(Brightness.dark);

  /// Transparent status bar with readable icons for header-only screens.
  static SystemUiOverlayStyle overlayStyle(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      systemStatusBarContrastEnforced: false,
    );
  }

  static ThemeData _buildTheme(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;

    // A generated scheme fills every role; the important ones are then set to
    // the exact palette above.
    final ColorScheme base = ColorScheme.fromSeed(
      seedColor: blue,
      brightness: brightness,
    );

    final ColorScheme colors = isDark
        ? base.copyWith(
            primary: lightBlue,
            onPrimary: darkBackground,
            primaryContainer: const Color(0xFF1E3A8A),
            onPrimaryContainer: const Color(0xFFDBEAFE),
            secondary: lightBlue,
            onSecondary: darkBackground,
            secondaryContainer: const Color(0xFF1E3A8A),
            onSecondaryContainer: const Color(0xFFDBEAFE),
            tertiary: lightBlue,
            onTertiary: darkBackground,
            tertiaryContainer: const Color(0xFF1E3A8A),
            onTertiaryContainer: const Color(0xFFDBEAFE),
            surface: darkBackground,
            onSurface: nearWhite,
            onSurfaceVariant: darkMuted,
            surfaceContainerLowest: const Color(0xFF0B1220),
            surfaceContainerLow: const Color(0xFF172033),
            surfaceContainer: darkSurface,
            surfaceContainerHigh: const Color(0xFF2A3648),
            surfaceContainerHighest: const Color(0xFF374151),
            outline: const Color(0xFF4B5563),
            outlineVariant: softBorderDark,
            inverseSurface: nearWhite,
            onInverseSurface: ink,
            inversePrimary: lightBlue,
          )
        : base.copyWith(
            primary: blue,
            onPrimary: white,
            primaryContainer: const Color(0xFFE8EFFC),
            onPrimaryContainer: const Color(0xFF17378A),
            secondary: blue,
            onSecondary: white,
            secondaryContainer: const Color(0xFFE8EFFC),
            onSecondaryContainer: const Color(0xFF17378A),
            tertiary: blue,
            onTertiary: white,
            tertiaryContainer: const Color(0xFFE8EFFC),
            onTertiaryContainer: const Color(0xFF17378A),
            surface: white,
            onSurface: ink,
            onSurfaceVariant: muted,
            surfaceContainerLowest: white,
            surfaceContainerLow: card,
            surfaceContainer: card,
            surfaceContainerHigh: card,
            surfaceContainerHighest: cardShade,
            outline: fieldBorder,
            outlineVariant: fieldBorder,
            inverseSurface: ink,
            onInverseSurface: white,
            inversePrimary: blue,
          );

    // Corner radii come from AppSpacing; button shape is unchanged.
    const BorderRadius fieldRadius = BorderRadius.all(
      Radius.circular(AppSpacing.fieldRadius),
    );
    const BorderRadius cardRadius = BorderRadius.all(
      Radius.circular(AppSpacing.cardRadius),
    );
    const BorderRadius dialogRadius = BorderRadius.all(
      Radius.circular(AppSpacing.dialogRadius),
    );
    const BorderRadius popupRadius = BorderRadius.all(
      Radius.circular(AppSpacing.popupRadius),
    );
    const BorderRadius sheetRadius = BorderRadius.vertical(
      top: Radius.circular(AppSpacing.sheetRadius),
    );
    const OutlinedBorder pillShape = StadiumBorder();

    const ButtonStyle baseButton = ButtonStyle(
      shape: WidgetStatePropertyAll<OutlinedBorder>(pillShape),
      padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(
        EdgeInsets.symmetric(horizontal: 14),
      ),
      minimumSize: WidgetStatePropertyAll<Size>(Size(130, 48)),
    );
    final ButtonStyle filledButton = baseButton.copyWith(
      backgroundColor: WidgetStatePropertyAll<Color>(colors.primary),
      foregroundColor: WidgetStatePropertyAll<Color>(colors.onPrimary),
    );
    final ButtonStyle outlineButton = baseButton.copyWith(
      foregroundColor: WidgetStatePropertyAll<Color>(colors.primary),
      side: WidgetStatePropertyAll<BorderSide>(
        BorderSide(color: colors.outline),
      ),
    );
    final ButtonStyle textButton = baseButton.copyWith(
      foregroundColor: WidgetStatePropertyAll<Color>(colors.primary),
    );

    final Color surfaceColor = isDark ? colors.surfaceContainer : white;
    final Color fieldFill = isDark ? colors.surfaceContainerLow : white;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: colors.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        centerTitle: false,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          systemStatusBarContrastEnforced: false,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: fieldFill,
        border: const OutlineInputBorder(borderRadius: fieldRadius),
        enabledBorder: OutlineInputBorder(
          borderRadius: fieldRadius,
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: fieldRadius,
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: fieldRadius,
          borderSide: BorderSide(color: colors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: fieldRadius,
          borderSide: BorderSide(color: colors.error, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: fieldRadius,
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        labelStyle: TextStyle(fontSize: 14, color: colors.onSurfaceVariant),
        floatingLabelStyle: TextStyle(fontSize: 12, color: colors.primary),
      ),
      cardTheme: CardThemeData(
        color: isDark ? colors.surfaceContainer : card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: cardRadius),
        margin: const EdgeInsets.symmetric(
          horizontal: AppSpacing.listHorizontalPadding,
          vertical: 6,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: sheetRadius),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: dialogRadius),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: surfaceColor,
        shape: const RoundedRectangleBorder(borderRadius: popupRadius),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(style: filledButton),
      filledButtonTheme: FilledButtonThemeData(style: filledButton),
      outlinedButtonTheme: OutlinedButtonThemeData(style: outlineButton),
      textButtonTheme: TextButtonThemeData(style: textButton),
      chipTheme: ChipThemeData(
        backgroundColor: isDark ? colors.surfaceContainerHigh : white,
        selectedColor: isDark ? colors.primaryContainer : selectedChipTint,
        secondarySelectedColor: isDark
            ? colors.primaryContainer
            : selectedChipTint,
        checkmarkColor: colors.primary,
        disabledColor: colors.surfaceContainerHighest,
        side: BorderSide(color: colors.outlineVariant),
        shape: pillShape,
        labelStyle: TextStyle(
          color: isDark ? colors.onPrimaryContainer : colors.primary,
          fontSize: 12,
        ),
        secondaryLabelStyle: TextStyle(color: colors.primary, fontSize: 12),
        padding: const EdgeInsets.symmetric(horizontal: 6),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color>((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.selected)) return colors.primary;
          return isDark ? colors.surfaceContainerLow : white;
        }),
        // Light: white tick on blue. Dark: dark tick on light-blue fill.
        checkColor: WidgetStatePropertyAll<Color>(colors.onPrimary),
        side: BorderSide(
          color: isDark ? colors.outline : uncheckedBoxBorder,
          width: 1.5,
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color>((
          Set<WidgetState> states,
        ) {
          return states.contains(WidgetState.selected)
              ? colors.primary
              : (isDark ? colors.outline : uncheckedBoxBorder);
        }),
        overlayColor: WidgetStatePropertyAll<Color>(
          colors.primary.withValues(alpha: 0.12),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color>((
          Set<WidgetState> states,
        ) {
          return states.contains(WidgetState.selected)
              ? colors.onPrimary
              : (isDark ? colors.onSurfaceVariant : uncheckedBoxBorder);
        }),
        trackColor: WidgetStateProperty.resolveWith<Color>((
          Set<WidgetState> states,
        ) {
          return states.contains(WidgetState.selected)
              ? colors.primary
              : colors.surfaceContainerHighest;
        }),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.primary,
        linearTrackColor: colors.surfaceContainerHighest,
        circularTrackColor: colors.surfaceContainerHighest,
        refreshBackgroundColor: surfaceColor,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: colors.primary,
        unselectedLabelColor: colors.onSurfaceVariant,
        indicatorColor: colors.primary,
        dividerColor: colors.outlineVariant,
        labelStyle: const TextStyle(fontWeight: FontWeight.w600),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
      ),
      // The Android selection handle is a blue circle under the cursor. Hide
      // it globally; numeric measurement fields also disable interactive
      // selection while keeping the blinking cursor.
      textSelectionTheme: TextSelectionThemeData(
        selectionHandleColor: Colors.transparent,
        cursorColor: colors.primary,
        selectionColor: colors.primary.withValues(alpha: 0.25),
      ),
      extensions: <ThemeExtension<dynamic>>[
        isDark ? OrderStatusColors.dark : OrderStatusColors.light,
      ],
    );
  }
}
