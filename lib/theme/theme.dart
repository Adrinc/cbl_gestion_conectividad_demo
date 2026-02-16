import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:uyfi_network_intelligence/helpers/globals.dart';
import 'package:uyfi_network_intelligence/main.dart';

const kThemeModeKey = '__theme_mode__';

void setDarkModeSetting(BuildContext context, ThemeMode themeMode) =>
    MyApp.of(context).setThemeMode(themeMode);

abstract class AppTheme {
  static ThemeMode get themeMode {
    final darkMode = prefs.getBool(kThemeModeKey);
    return darkMode == null
        ? ThemeMode.light
        : darkMode
            ? ThemeMode.dark
            : ThemeMode.light;
  }

  static LightModeTheme lightTheme = LightModeTheme();
  static DarkModeTheme darkTheme = DarkModeTheme();

  static void saveThemeMode(ThemeMode mode) => mode == ThemeMode.system
      ? prefs.remove(kThemeModeKey)
      : prefs.setBool(kThemeModeKey, mode == ThemeMode.dark);

  static AppTheme of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkTheme : lightTheme;

  // Base colors
  Color get primary;
  Color get primaryHover;
  Color get secondary;
  Color get secondaryHover;
  Color get accent;
  Color get background;
  Color get surface;
  Color get border;

  // Status colors
  Color get success;
  Color get warning;
  Color get error;
  Color get neutral;

  // Text colors
  Color get textPrimary;
  Color get textSecondary;
  Color get textDisabled;

  String get title1Family => typography.title1Family;
  TextStyle get title1 => typography.title1;
  String get title2Family => typography.title2Family;
  TextStyle get title2 => typography.title2;
  String get title3Family => typography.title3Family;
  TextStyle get title3 => typography.title3;
  String get subtitle1Family => typography.subtitle1Family;
  TextStyle get subtitle1 => typography.subtitle1;
  String get subtitle2Family => typography.subtitle2Family;
  TextStyle get subtitle2 => typography.subtitle2;
  String get bodyText1Family => typography.bodyText1Family;
  TextStyle get bodyText1 => typography.bodyText1;
  String get bodyText2Family => typography.bodyText2Family;
  TextStyle get bodyText2 => typography.bodyText2;
  String get bodyText3Family => typography.bodyText3Family;
  TextStyle get bodyText3 => typography.bodyText3;
  String get plutoDataTextFamily => typography.plutoDataTextFamily;
  TextStyle get plutoDataText => typography.plutoDataText;
  String get copyRightTextFamily => typography.copyRightTextFamily;
  TextStyle get copyRightText => typography.copyRightText;

  Typography get typography => ThemeTypography(this);
}

class LightModeTheme extends AppTheme {
  // Base colors - UYFI Network Platform Light Mode
  @override
  Color get primary => const Color(0xFF1E3A8A); // Deep institutional blue
  @override
  Color get primaryHover => const Color(0xFF1D4ED8); // Brighter blue hover
  @override
  Color get secondary => const Color(0xFF0EA5E9); // Bright blue - connectivity
  @override
  Color get secondaryHover => const Color(0xFF0284C7); // Darker cyan hover
  @override
  Color get accent =>
      const Color(0xFF8B5CF6); // Elegant purple - AI/optimization
  @override
  Color get background => const Color(0xFFF8FAFC); // Light gray background
  @override
  Color get surface => const Color(0xFFFFFFFF); // White surface
  @override
  Color get border => const Color(0xFFE2E8F0); // Light border

  // Status colors
  @override
  Color get success =>
      const Color(0xFF059669); // Elegant green - online/healthy
  @override
  Color get warning => const Color(0xFFF59E0B); // Soft amber - warning/degraded
  @override
  Color get error =>
      const Color(0xFFDC2626); // Controlled red - critical/offline
  @override
  Color get neutral =>
      const Color(0xFF64748B); // Gray - pending/inactive/suspended

  // Text colors
  @override
  Color get textPrimary => const Color(0xFF0F172A); // Dark blue-gray
  @override
  Color get textSecondary => const Color(0xFF475569); // Medium gray
  @override
  Color get textDisabled => const Color(0xFF94A3B8); // Light gray
}

class DarkModeTheme extends AppTheme {
  // Base colors - UYFI Network Platform Dark Mode
  @override
  Color get primary => const Color(0xFF3B82F6); // Bright blue
  @override
  Color get primaryHover => const Color(0xFF60A5FA); // Lighter blue hover
  @override
  Color get secondary => const Color(0xFF06B6D4); // Cyan - connectivity
  @override
  Color get secondaryHover => const Color(0xFF0891B2); // Darker cyan hover
  @override
  Color get accent => const Color(0xFFA78BFA); // Light purple - AI
  @override
  Color get background => const Color(0xFF0F172A); // Deep dark blue
  @override
  Color get surface => const Color(0xFF1E293B); // Slate surface
  @override
  Color get border => const Color(0xFF334155); // Dark border

  // Status colors
  @override
  Color get success => const Color(0xFF10B981); // Light green - online
  @override
  Color get warning => const Color(0xFFFBBF24); // Bright amber - warning
  @override
  Color get error => const Color(0xFFEF4444); // Red - critical
  @override
  Color get neutral => const Color(0xFF94A3B8); // Gray - inactive

  // Text colors
  @override
  Color get textPrimary => const Color(0xFFF1F5F9); // Off-white
  @override
  Color get textSecondary => const Color(0xFF94A3B8); // Light gray
  @override
  Color get textDisabled => const Color(0xFF64748B); // Muted gray
}

extension TextStyleHelper on TextStyle {
  TextStyle override({
    required String fontFamily,
    Color? color,
    double? fontSize,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    double? letterSpacing,
    bool useGoogleFonts = true,
    TextDecoration? decoration,
    TextDecorationStyle? decorationStyle,
    double? lineHeight,
  }) =>
      useGoogleFonts
          ? GoogleFonts.getFont(
              fontFamily,
              color: color ?? this.color,
              fontSize: fontSize ?? this.fontSize,
              fontWeight: fontWeight ?? this.fontWeight,
              fontStyle: fontStyle ?? this.fontStyle,
              letterSpacing: letterSpacing ?? this.letterSpacing,
              decoration: decoration,
              decorationStyle: decorationStyle,
              height: lineHeight,
            )
          : copyWith(
              fontFamily: fontFamily,
              color: color,
              fontSize: fontSize,
              fontWeight: fontWeight,
              letterSpacing: letterSpacing,
              fontStyle: fontStyle,
              decoration: decoration,
              decorationStyle: decorationStyle,
              height: lineHeight,
            );
}

abstract class Typography {
  String get title1Family;
  TextStyle get title1;
  String get title2Family;
  TextStyle get title2;
  String get title3Family;
  TextStyle get title3;
  String get subtitle1Family;
  TextStyle get subtitle1;
  String get subtitle2Family;
  TextStyle get subtitle2;
  String get bodyText1Family;
  TextStyle get bodyText1;
  String get bodyText2Family;
  TextStyle get bodyText2;
  String get bodyText3Family;
  TextStyle get bodyText3;
  String get plutoDataTextFamily;
  TextStyle get plutoDataText;
  String get copyRightTextFamily;
  TextStyle get copyRightText;
}

class ThemeTypography extends Typography {
  ThemeTypography(this.theme);

  final AppTheme theme;

  @override
  String get title1Family => 'Inter';
  @override
  TextStyle get title1 => GoogleFonts.inter(
        fontSize: 48,
        color: theme.textPrimary,
        fontWeight: FontWeight.bold,
        letterSpacing: -0.5,
      );
  @override
  String get title2Family => 'Inter';
  @override
  TextStyle get title2 => GoogleFonts.inter(
        fontSize: 36,
        color: theme.textPrimary,
        fontWeight: FontWeight.bold,
        letterSpacing: -0.5,
      );
  @override
  String get title3Family => 'Inter';
  @override
  TextStyle get title3 => GoogleFonts.inter(
        fontSize: 28,
        color: theme.textPrimary,
        fontWeight: FontWeight.bold,
        letterSpacing: -0.3,
      );

  @override
  String get subtitle1Family => 'Inter';
  @override
  TextStyle get subtitle1 => GoogleFonts.inter(
        fontSize: 20,
        color: theme.textPrimary,
        fontWeight: FontWeight.w600,
      );
  @override
  String get subtitle2Family => 'Inter';
  @override
  TextStyle get subtitle2 => GoogleFonts.inter(
        fontSize: 18,
        color: theme.textPrimary,
        fontWeight: FontWeight.w600,
      );

  @override
  String get bodyText1Family => 'Inter';
  @override
  TextStyle get bodyText1 => GoogleFonts.inter(
        fontSize: 16,
        color: theme.textPrimary,
        fontWeight: FontWeight.normal,
      );
  @override
  String get bodyText2Family => 'Inter';
  @override
  TextStyle get bodyText2 => GoogleFonts.inter(
        fontSize: 14,
        color: theme.textPrimary,
        fontWeight: FontWeight.normal,
      );
  @override
  String get bodyText3Family => 'Inter';
  @override
  TextStyle get bodyText3 => GoogleFonts.inter(
        fontSize: 12,
        color: theme.textSecondary,
        fontWeight: FontWeight.normal,
      );
  @override
  String get plutoDataTextFamily => 'Inter';
  @override
  TextStyle get plutoDataText => GoogleFonts.inter(
        fontSize: 13,
        color: theme.textPrimary,
        fontWeight: FontWeight.normal,
      );
  @override
  String get copyRightTextFamily => 'Inter';
  @override
  TextStyle get copyRightText => GoogleFonts.inter(
        fontSize: 11,
        color: theme.textSecondary,
        fontWeight: FontWeight.w500,
      );
}
