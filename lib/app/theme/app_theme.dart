import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'ledger_style.dart';
import 'ledger_tokens.dart';

/// Font families bundled with the app (see pubspec.yaml).
abstract final class AppFonts {
  /// UI text and figures in both languages. Includes Devanagari.
  static const sans = 'NotoSans';

  /// Width 75, SemiBold: long amounts condense before they wrap.
  static const sansCondensed = 'NotoSansCondensed';

  /// Section and screen titles (Nepali shapes; contains Latin too).
  static const serif = 'NotoSerifDevanagari';

  /// The English wordmark and English titles of 28sp and more only.
  static const display = 'RozhaOne';

  /// Nepali localized forms of झ ५ ८ ९ apply only with this locale. It is set
  /// on every style, because Nepali names also appear in the English UI.
  static const nepali = Locale('ne');
}

/// Amount styles from the type scale. Noto Sans figures are tabular, so
/// columns of amounts line up in either numeral system.
abstract final class AppText {
  static const _figures = [FontFeature.tabularFigures()];

  static TextStyle _amount(double size, double lineHeight) => TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: size,
    height: lineHeight / size,
    fontWeight: FontWeight.w600,
    fontFeatures: _figures,
    locale: AppFonts.nepali,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The net figure on Home; the amount display in forms.
  static final amountHero = _amount(32, 40);

  /// Summary rows.
  static final amountTile = _amount(22, 30);

  /// List rows.
  static final amountRow = _amount(17, 26);
}

/// The Mithila Harvest Ledger theme: ruled cream paper, ink text, Forest
/// Green actions, borders instead of shadows.
class AppTheme {
  AppTheme._();

  static ThemeData light({bool sun = false}) {
    final style = sun ? LedgerStyle.sunMode : LedgerStyle.light;
    const ink = LedgerTokens.ledgerInk;
    final secondary = style.secondaryText;
    final page = style.page;

    final scheme = ColorScheme(
      brightness: Brightness.light,
      primary: LedgerTokens.forestGreen,
      onPrimary: Colors.white,
      primaryContainer: LedgerTokens.softCream,
      onPrimaryContainer: LedgerTokens.greenInk,
      secondary: LedgerTokens.greenInk,
      onSecondary: Colors.white,
      secondaryContainer: LedgerTokens.softCream,
      onSecondaryContainer: ink,
      tertiary: LedgerTokens.goldInk,
      onTertiary: Colors.white,
      tertiaryContainer: LedgerTokens.goldWash,
      onTertiaryContainer: LedgerTokens.goldInk,
      error: LedgerTokens.terracottaInk,
      onError: Colors.white,
      errorContainer: LedgerTokens.terracottaWash,
      onErrorContainer: LedgerTokens.terracottaInk,
      surface: page,
      onSurface: ink,
      onSurfaceVariant: secondary,
      surfaceDim: LedgerTokens.paperLines,
      surfaceBright: LedgerTokens.paperWhite,
      surfaceContainerLowest: LedgerTokens.paperWhite,
      surfaceContainerLow: LedgerTokens.paperWhite,
      surfaceContainer: LedgerTokens.paperWhite,
      surfaceContainerHigh: sun ? LedgerTokens.paperWhite : LedgerTokens.ledgerCream,
      surfaceContainerHighest: LedgerTokens.softCream,
      outline: LedgerTokens.fieldBorder,
      outlineVariant: LedgerTokens.paperLines,
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: ink,
      onInverseSurface: LedgerTokens.ledgerCream,
      inversePrimary: LedgerTokens.softCream,
      surfaceTint: Colors.transparent,
    );

    // Sun mode: body text one weight step heavier.
    final body = sun ? FontWeight.w500 : FontWeight.w400;
    final strong = sun ? FontWeight.w700 : FontWeight.w600;

    TextStyle sans(double size, double lineHeight, FontWeight weight, {Color? color}) => TextStyle(
      fontFamily: AppFonts.sans,
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
      color: color ?? ink,
      locale: AppFonts.nepali,
      leadingDistribution: TextLeadingDistribution.even,
    );

    TextStyle serif(double size, double lineHeight, FontWeight weight) => TextStyle(
      fontFamily: AppFonts.serif,
      fontFamilyFallback: const [AppFonts.sans],
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
      color: ink,
      locale: AppFonts.nepali,
      leadingDistribution: TextLeadingDistribution.even,
    );

    final textTheme = TextTheme(
      displayLarge: serif(40, 52, FontWeight.w800),
      displayMedium: serif(34, 44, FontWeight.w800),
      displaySmall: serif(28, 36, FontWeight.w800),
      headlineLarge: sans(32, 40, FontWeight.w600),
      headlineMedium: sans(28, 36, FontWeight.w600),
      headlineSmall: serif(24, 34, FontWeight.w700),
      titleLarge: serif(20, 30, FontWeight.w700),
      titleMedium: sans(17, 26, strong),
      titleSmall: sans(15, 23, strong),
      bodyLarge: sans(16, 24, body),
      bodyMedium: sans(15, 23, body),
      bodySmall: sans(13.5, 21, body, color: secondary),
      labelLarge: sans(15.5, 22, strong),
      labelMedium: sans(14, 21, FontWeight.w500),
      labelSmall: sans(12.5, 18, FontWeight.w500, color: secondary),
    );

    const radius8 = BorderRadius.all(Radius.circular(8));
    // Soft, generous corners: 14 for controls, 20 for cards.
    const radius14 = BorderRadius.all(Radius.circular(14));
    const rounded = RoundedRectangleBorder(borderRadius: radius14);
    const cream = LedgerTokens.ledgerCream;
    const fieldSide = BorderSide(color: LedgerTokens.fieldBorder);

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: AppFonts.sans,
      textTheme: textTheme,
      extensions: [style],
    );

    return base.copyWith(
      scaffoldBackgroundColor: page,
      canvasColor: page,
      dividerColor: LedgerTokens.paperLines,
      // Every screen opens under the same Forest Green band as Home, with
      // rounded lower corners.
      appBarTheme: AppBarTheme(
        backgroundColor: LedgerTokens.forestGreen,
        foregroundColor: cream,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        centerTitle: false,
        toolbarHeight: 64,
        titleSpacing: 20,
        titleTextStyle: textTheme.titleLarge?.copyWith(color: cream),
        iconTheme: const IconThemeData(color: cream),
        actionsIconTheme: const IconThemeData(color: cream),
        systemOverlayStyle: SystemUiOverlayStyle.light,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(24))),
      ),
      cardTheme: CardThemeData(
        color: LedgerTokens.paperWhite,
        elevation: sun ? 0 : 1,
        shadowColor: LedgerTokens.ledgerInk.withValues(alpha: 0.14),
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(20)),
          side: sun ? const BorderSide(color: LedgerTokens.paperLines) : BorderSide.none,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: LedgerTokens.forestGreen,
          foregroundColor: Colors.white,
          disabledBackgroundColor: LedgerTokens.paperLines,
          disabledForegroundColor: LedgerTokens.secondaryInk,
          minimumSize: const Size(64, 56),
          shape: rounded,
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 16.5),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: LedgerTokens.greenInk,
          minimumSize: const Size(64, 52),
          shape: rounded,
          side: fieldSide,
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: LedgerTokens.greenInk,
          minimumSize: const Size(48, 48),
          shape: rounded,
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(minimumSize: const Size(48, 48))),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: LedgerTokens.paperWhite,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: const OutlineInputBorder(borderRadius: radius14, borderSide: fieldSide),
        enabledBorder: const OutlineInputBorder(borderRadius: radius14, borderSide: fieldSide),
        focusedBorder: const OutlineInputBorder(
          borderRadius: radius14,
          borderSide: BorderSide(color: LedgerTokens.forestGreen, width: 2),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: radius14,
          borderSide: BorderSide(color: LedgerTokens.terracottaInk, width: 1.5),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: radius14,
          borderSide: BorderSide(color: LedgerTokens.terracottaInk, width: 2),
        ),
        labelStyle: textTheme.bodyLarge?.copyWith(color: secondary),
        floatingLabelStyle: textTheme.bodyMedium?.copyWith(color: LedgerTokens.greenInk, fontWeight: FontWeight.w600),
        helperStyle: textTheme.bodySmall,
        hintStyle: textTheme.bodyLarge?.copyWith(color: secondary),
        errorStyle: textTheme.bodySmall?.copyWith(color: LedgerTokens.terracottaInk, fontWeight: FontWeight.w600),
        prefixIconColor: secondary,
        suffixIconColor: secondary,
      ),
      chipTheme: base.chipTheme.copyWith(
        labelStyle: textTheme.labelMedium?.copyWith(color: ink),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(color: LedgerTokens.greenInk),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
        side: fieldSide,
        backgroundColor: LedgerTokens.paperWhite,
        selectedColor: LedgerTokens.softCream,
        checkmarkColor: LedgerTokens.greenInk,
        iconTheme: const IconThemeData(color: ink, size: 18),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: page,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: LedgerTokens.softCream,
        indicatorShape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) =>
              IconThemeData(color: states.contains(WidgetState.selected) ? LedgerTokens.forestGreen : secondary),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => textTheme.labelMedium?.copyWith(
            color: states.contains(WidgetState.selected) ? LedgerTokens.greenInk : secondary,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
      // Tabs sit in the green band.
      tabBarTheme: TabBarThemeData(
        labelColor: cream,
        unselectedLabelColor: cream.withValues(alpha: 0.72),
        indicatorColor: LedgerTokens.mint,
        indicator: const UnderlineTabIndicator(
          borderSide: BorderSide(color: LedgerTokens.mint, width: 3),
          borderRadius: BorderRadius.vertical(top: Radius.circular(3)),
        ),
        dividerColor: Colors.transparent,
        labelStyle: textTheme.labelLarge,
        unselectedLabelStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w500),
      ),
      listTileTheme: ListTileThemeData(
        minVerticalPadding: 12,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        iconColor: secondary,
        textColor: ink,
        titleTextStyle: textTheme.bodyLarge,
        subtitleTextStyle: textTheme.bodySmall,
      ),
      dividerTheme: const DividerThemeData(color: LedgerTokens.paperLines, space: 1, thickness: 1),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ink,
        actionTextColor: LedgerTokens.softCream,
        shape: rounded,
        contentTextStyle: textTheme.bodyLarge?.copyWith(color: LedgerTokens.ledgerCream),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: LedgerTokens.forestGreen,
        foregroundColor: Colors.white,
        elevation: 3,
        focusElevation: 3,
        hoverElevation: 3,
        highlightElevation: 3,
        extendedTextStyle: textTheme.labelLarge?.copyWith(fontSize: 16.5),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(28))),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          minimumSize: const Size(48, 48),
          textStyle: textTheme.labelLarge,
          side: fieldSide,
          backgroundColor: LedgerTokens.paperWhite,
          foregroundColor: ink,
          selectedBackgroundColor: LedgerTokens.softCream,
          selectedForegroundColor: LedgerTokens.greenInk,
          shape: rounded,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : LedgerTokens.fieldBorder,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? LedgerTokens.forestGreen : LedgerTokens.paperWhite,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? LedgerTokens.forestGreen : LedgerTokens.fieldBorder,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? LedgerTokens.forestGreen : Colors.transparent,
        ),
        side: const BorderSide(color: LedgerTokens.fieldBorder, width: 1.5),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? LedgerTokens.forestGreen : LedgerTokens.fieldBorder,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: LedgerTokens.forestGreen),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: LedgerTokens.paperWhite,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        elevation: 3,
        modalElevation: 3,
        dragHandleColor: LedgerTokens.fieldBorder,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: LedgerTokens.paperWhite,
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(24))),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyLarge,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: LedgerTokens.paperWhite,
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        shape: const RoundedRectangleBorder(
          borderRadius: radius14,
          side: BorderSide(color: LedgerTokens.paperLines),
        ),
        textStyle: textTheme.bodyLarge,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: const BoxDecoration(color: LedgerTokens.ledgerInk, borderRadius: radius8),
        textStyle: textTheme.bodySmall?.copyWith(color: LedgerTokens.ledgerCream),
      ),
      datePickerTheme: const DatePickerThemeData(
        backgroundColor: LedgerTokens.paperWhite,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: LedgerTokens.forestGreen,
        headerForegroundColor: Colors.white,
      ),
      timePickerTheme: const TimePickerThemeData(backgroundColor: LedgerTokens.paperWhite),
    );
  }
}
