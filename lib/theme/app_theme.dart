import 'package:flutter/material.dart';

/// Brand colors that are the same in light and dark mode.
class AppColors {
  static const brass = Color(0xFFE8C78C);
  static const blue = Color(0xFF285A43);
  static const navy = Color(0xFF153A2B);
  static const pale = Color(0xFFE9EEE2);
  static const ink = Color(0xFF264433);
  static const title = Color(0xFF253D30);
  static const muted = Color(0xFF68776A);
  static const line = Color(0xFFDCDDD1);
  static const green = Color(0xFF276B4C);
  static const greenBg = Color(0xFFE3F1E6);
  static const red = Color(0xFFA72E43);
  static const redBg = Color(0xFFFFF0F0);
}

/// Change the app font here (must match the family name in pubspec.yaml).
const String appFont = 'Poppins';

/// All colors that change between light and dark mode.
/// Use it in widgets with:  final p = context.pal;
class AppPalette extends ThemeExtension<AppPalette> {
  final Color bg, card, border, line, title, body, muted, label, hint;
  final Color soft, paleBtn, softBorder, uploadBg, uploadBorder, avatar;
  final Color thumbStart, thumbEnd, photoStart, photoEnd;
  final Color foundBg, found, lostBg, lost, dangerBg, danger;
  final Color navIdle, divider, accent, primary, appBar, brand, splashEnd;

  const AppPalette({
    required this.bg,
    required this.card,
    required this.border,
    required this.line,
    required this.title,
    required this.body,
    required this.muted,
    required this.label,
    required this.hint,
    required this.soft,
    required this.paleBtn,
    required this.softBorder,
    required this.uploadBg,
    required this.uploadBorder,
    required this.avatar,
    required this.thumbStart,
    required this.thumbEnd,
    required this.photoStart,
    required this.photoEnd,
    required this.foundBg,
    required this.found,
    required this.lostBg,
    required this.lost,
    required this.dangerBg,
    required this.danger,
    required this.navIdle,
    required this.divider,
    required this.accent,
    required this.primary,
    required this.appBar,
    required this.brand,
    required this.splashEnd,
  });

  static const light = AppPalette(
    bg: Color(0xFFF6F3EB),
    card: Color(0xFFFFFEFA),
    border: Color(0xFFE4E1D6),
    line: Color(0xFFDCDDD1),
    title: Color(0xFF253D30),
    body: Color(0xFF465A4C),
    muted: Color(0xFF68776A),
    label: Color(0xFF526454),
    hint: Color(0xFF778477),
    soft: Color(0xFFF0F1E8),
    paleBtn: Color(0xFFE9EEE2),
    softBorder: Color(0xFFC9D4C3),
    uploadBg: Color(0xFFEEF2E7),
    uploadBorder: Color(0xFF8FA58D),
    avatar: Color(0xFFDFE8D8),
    thumbStart: Color(0xFFE9E7D9),
    thumbEnd: Color(0xFFD4DDCA),
    photoStart: Color(0xFFEFEEE2),
    photoEnd: Color(0xFFCCD9C6),
    foundBg: Color(0xFFE3F1E6),
    found: Color(0xFF276B4C),
    lostBg: Color(0xFFFFF0F0),
    lost: Color(0xFFA72E43),
    dangerBg: Color(0xFFFFF0F0),
    danger: Color(0xFFA72E43),
    navIdle: Color(0xFF58695D),
    divider: Color(0xFFE6E2D7),
    accent: Color(0xFF285A43),
    primary: Color(0xFF285A43),
    appBar: Color(0xFF153A2B),
    brand: Color(0xFF153A2B),
    splashEnd: Color(0xFFE8EDE0),
  );

  static const dark = AppPalette(
    bg: Color(0xFF121416),
    card: Color(0xFF1E2225),
    border: Color(0xFF383F43),
    line: Color(0xFF42494D),
    title: Color(0xFFF5F2EB),
    body: Color(0xFFE0DFD8),
    muted: Color(0xFFB0B6B8),
    label: Color(0xFFCFD0C9),
    hint: Color(0xFFA6ADB0),
    soft: Color(0xFF282E30),
    paleBtn: Color(0xFF363E37),
    softBorder: Color(0xFF59665A),
    uploadBg: Color(0xFF262D2D),
    uploadBorder: Color(0xFF809786),
    avatar: Color(0xFF35433B),
    thumbStart: Color(0xFF35433B),
    thumbEnd: Color(0xFF252D2C),
    photoStart: Color(0xFF34423C),
    photoEnd: Color(0xFF222B29),
    foundBg: Color(0xFF203A30),
    found: Color(0xFF9DDBB7),
    lostBg: Color(0xFF402C2F),
    lost: Color(0xFFFFC0B7),
    dangerBg: Color(0xFF39272A),
    danger: Color(0xFFFFC0B7),
    navIdle: Color(0xFFB7BDC0),
    divider: Color(0xFF343B3F),
    accent: Color(0xFFE8C78C),
    primary: Color(0xFFBFDAB9),
    appBar: Color(0xFF1B2022),
    brand: Color(0xFFEEE6D5),
    splashEnd: Color(0xFF101213),
  );

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return t < 0.5 ? this : other;
  }
}

extension PaletteContext on BuildContext {
  AppPalette get pal =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}

ThemeData buildAppTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final p = isDark ? AppPalette.dark : AppPalette.light;
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(13),
    borderSide: BorderSide(color: p.line),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: appFont,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.blue,
      brightness: brightness,
      primary: p.primary,
      onPrimary: isDark ? const Color(0xFF17251B) : Colors.white,
      secondary: p.accent,
      onSurface: p.title,
      error: p.danger,
      surface: p.card,
      onSurfaceVariant: p.muted,
      outline: p.border,
      outlineVariant: p.line,
      secondaryContainer: p.paleBtn,
      onSecondaryContainer: p.title,
      primaryContainer: p.paleBtn,
      onPrimaryContainer: p.title,
      surfaceContainer: p.card,
      surfaceContainerHigh: p.soft,
    ),
    scaffoldBackgroundColor: p.bg,
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: p.accent)),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(foregroundColor: p.accent, side: BorderSide(color: p.border))),
    snackBarTheme: SnackBarThemeData(backgroundColor: isDark ? const Color(0xFF39463E) : AppColors.navy,
      contentTextStyle: const TextStyle(color: Colors.white), behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
    cardColor: p.card,
    dividerColor: p.divider,
    extensions: [p],
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: BorderSide(color: p.accent, width: 1.5),
      ),
      labelStyle: TextStyle(color: p.label),
      prefixIconColor: p.muted,
      suffixIconColor: p.muted,
      hintStyle: TextStyle(color: p.hint, fontSize: 13),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: p.appBar,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: const TextStyle(
        fontFamily: appFont,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
    ),
  );
}
