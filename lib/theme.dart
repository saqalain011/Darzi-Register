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
  // Dark (AMOLED) palette. Light theme constants above are unchanged.
  static const Color darkBackground = Color(0xFF000000);
  static const Color darkSurface = Color(0xFF141414);
  static const Color nearWhite = Color(0xFFF2F2F2);
  static const Color darkMuted = Color(0xFF9A9A9A);
  static const Color softBorderDark = Color(0xFF2E2E2E);
  static const Color hairlineDark = Color(0xFF262626);
  static const Color onPrimaryDark = Color(0xFF0B1220);
  static const Color errorDark = Color(0xFFFF8A80);
  static const Color onErrorDark = Color(0xFF0B1220);
  static const Color errorContainerDark = Color(0xFF4A1D1D);
  static const Color onErrorContainerDark = Color(0xFFFFCDD2);
  static const Color heroPlaceholderDark = Color(0xFF1E1E1E);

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
  static const Color skeletonBaseDark = Color(0xFF141414);
  static const Color skeletonHighlightDark = Color(0xFF1E1E1E);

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
            onPrimary: onPrimaryDark,
            primaryContainer: const Color(0xFF14213D),
            onPrimaryContainer: const Color(0xFFBFDBFE),
            secondary: lightBlue,
            onSecondary: onPrimaryDark,
            secondaryContainer: const Color(0xFF14213D),
            onSecondaryContainer: const Color(0xFFBFDBFE),
            tertiary: lightBlue,
            onTertiary: onPrimaryDark,
            tertiaryContainer: const Color(0xFF14213D),
            onTertiaryContainer: const Color(0xFFBFDBFE),
            surface: darkBackground,
            onSurface: nearWhite,
            onSurfaceVariant: darkMuted,
            surfaceContainerLowest: darkBackground,
            surfaceContainerLow: darkSurface,
            surfaceContainer: darkSurface,
            surfaceContainerHigh: darkSurface,
            surfaceContainerHighest: const Color(0xFF1E1E1E),
            outline: softBorderDark,
            outlineVariant: hairlineDark,
            error: errorDark,
            onError: onErrorDark,
            errorContainer: errorContainerDark,
            onErrorContainer: onErrorContainerDark,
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
    // Buttons use the app's existing rounded-rectangle corner radius, not a pill.
    const OutlinedBorder buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(AppSpacing.fieldRadius)),
    );

    const ButtonStyle baseButton = ButtonStyle(
      shape: WidgetStatePropertyAll<OutlinedBorder>(buttonShape),
      padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(
        EdgeInsets.symmetric(horizontal: 14),
      ),
      minimumSize: WidgetStatePropertyAll<Size>(Size(130, 48)),
    );
    final Color surfaceColor = isDark ? colors.surfaceContainer : white;
    final Color fieldFill = isDark ? Colors.transparent : white;
    final Color fieldBorderColor = isDark
        ? softBorderDark
        : colors.outlineVariant;

    // One readable type scale for the whole app. Screens should use these
    // styles instead of hard-coded font sizes.
    final TextTheme textTheme = Typography.material2021().black.copyWith(
      displayLarge: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: colors.onSurface,
      ),
      headlineLarge: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: colors.onSurface,
      ),
      headlineMedium: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: colors.onSurface,
      ),
      headlineSmall: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: colors.onSurfaceVariant,
      ),
      titleLarge: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: colors.onSurface,
      ),
      titleMedium: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: colors.onSurface,
      ),
      titleSmall: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: colors.onSurface,
      ),
      // bodyLarge is also the default style for EditableText (18 sp fields).
      bodyLarge: TextStyle(fontSize: 18, color: colors.onSurface),
      bodyMedium: TextStyle(fontSize: 17, color: colors.onSurface),
      bodySmall: TextStyle(fontSize: 15, color: colors.onSurfaceVariant),
      labelLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: colors.onSurface,
      ),
      labelMedium: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: colors.onSurfaceVariant,
      ),
      labelSmall: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
    );

    final ButtonStyle readableButton = baseButton.copyWith(
      textStyle: WidgetStatePropertyAll<TextStyle>(textTheme.labelLarge!),
    );
    final ButtonStyle filledButton = readableButton.copyWith(
      backgroundColor: WidgetStatePropertyAll<Color>(colors.primary),
      foregroundColor: WidgetStatePropertyAll<Color>(colors.onPrimary),
    );
    final ButtonStyle outlineButton = readableButton.copyWith(
      foregroundColor: WidgetStatePropertyAll<Color>(colors.primary),
      side: WidgetStatePropertyAll<BorderSide>(
        BorderSide(color: colors.outline),
      ),
    );
    final ButtonStyle textButton = readableButton.copyWith(
      foregroundColor: WidgetStatePropertyAll<Color>(colors.primary),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      textTheme: textTheme,
      scaffoldBackgroundColor: colors.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        centerTitle: false,
        elevation: 0,
        titleTextStyle: textTheme.titleLarge,
        toolbarTextStyle: textTheme.bodyMedium,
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
          borderSide: BorderSide(color: fieldBorderColor),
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
          borderSide: BorderSide(color: fieldBorderColor),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        hintStyle: textTheme.bodyLarge!.copyWith(
          fontSize: 17,
          color: colors.onSurfaceVariant,
        ),
        labelStyle: textTheme.bodyLarge!.copyWith(
          color: colors.onSurfaceVariant,
        ),
        // Explicit 14 sp floating label: Flutter's 0.75 shrink is not relied on.
        floatingLabelStyle: textTheme.titleSmall!.copyWith(
          fontSize: 14,
          color: colors.primary,
        ),
        helperStyle: textTheme.labelMedium,
        errorStyle: textTheme.labelMedium,
        counterStyle: textTheme.labelMedium,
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
      snackBarTheme: SnackBarThemeData(
        contentTextStyle: textTheme.bodyMedium,
        backgroundColor: isDark ? colors.surfaceContainer : card,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: dialogRadius),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: surfaceColor,
        textStyle: textTheme.bodyMedium,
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
        labelStyle: textTheme.labelMedium!.copyWith(
          color: isDark ? colors.onPrimaryContainer : colors.primary,
          fontSize: 15,
        ),
        secondaryLabelStyle: textTheme.labelMedium!.copyWith(
          color: colors.primary,
          fontSize: 15,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 6),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color>((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.selected)) return colors.primary;
          return isDark ? colors.surfaceContainerLow : white;
        }),
        // The check mark stays white in both themes (as requested).
        checkColor: const WidgetStatePropertyAll<Color>(Colors.white),
        side: BorderSide(
          color: isDark ? softBorderDark : uncheckedBoxBorder,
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
        labelStyle: textTheme.titleMedium,
        unselectedLabelStyle: textTheme.bodyMedium,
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
