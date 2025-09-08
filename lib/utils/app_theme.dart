import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Modern Professional Color Palette
  static const Color primaryColor = Color(0xFF6366F1); // Indigo
  static const Color secondaryColor = Color(0xFF06B6D4); // Cyan
  static const Color accentColor = Color(0xFFEC4899); // Pink
  static const Color successColor = Color(0xFF10B981); // Emerald
  static const Color warningColor = Color(0xFFF59E0B); // Amber
  static const Color errorColor = Color(0xFFEF4444); // Red

  // Background Colors
  static const Color backgroundColor = Color(0xFFFAFAFA);
  static const Color surfaceColor = Color(0xFFFFFFFF);
  static const Color cardColor = Color(0xFFFFFFFF);

  // Text Colors
  static const Color textPrimary = Color(0xFF1F2937);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textLight = Color(0xFF9CA3AF);

  // Node Colors
  static const Color activeNodeColor = Color(0xFF6366F1);
  static const Color inactiveNodeColor = Color(0xFFF1F5F9);
  static const Color nodeTextColor = Color(0xFF1F2937);
  static const Color activeNodeTextColor = Color(0xFFFFFFFF);

  // Enhanced Connection Colors
  static const Color connectionColor = Color(0xFF8B5CF6);
  static const Color connectionActiveColor = Color(0xFF6366F1);
  static const Color connectionGradientStart = Color(0xFF8B5CF6);
  static const Color connectionGradientEnd = Color(0xFF06B6D4);

  // Navbar Colors
  static const Color navbarBackground = Color(0xFFFFFFFF);
  static const Color navbarShadow = Color(0x0A000000);

  // Footer Colors
  static const Color footerBackground = Color(0xFF1F2937);
  static const Color footerText = Color(0xFFD1D5DB);

  // Montserrat Typography System using Google Fonts
  static String get primaryFontFamily => GoogleFonts.montserrat().fontFamily!;
  static String get monospaceFont => GoogleFonts.jetBrainsMono().fontFamily!;
  static String get displayFont => GoogleFonts.montserrat().fontFamily!;

  // Text Styles with Montserrat
  static TextStyle get displayLarge => GoogleFonts.montserrat(
        fontSize: 48,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.02,
        height: 1.1,
        color: textPrimary,
      );

  static TextStyle get displayMedium => GoogleFonts.montserrat(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.015,
        height: 1.2,
        color: textPrimary,
      );

  static TextStyle get headingLarge => GoogleFonts.montserrat(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.01,
        height: 1.3,
        color: textPrimary,
      );

  static TextStyle get headingMedium => GoogleFonts.montserrat(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.005,
        height: 1.4,
        color: textPrimary,
      );

  static TextStyle get headingSmall => GoogleFonts.montserrat(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        height: 1.4,
        color: textPrimary,
      );

  static TextStyle get bodyLarge => GoogleFonts.montserrat(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.01,
        height: 1.6,
        color: textPrimary,
      );

  static TextStyle get bodyMedium => GoogleFonts.montserrat(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.015,
        height: 1.5,
        color: textSecondary,
      );

  static TextStyle get bodySmall => GoogleFonts.montserrat(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.02,
        height: 1.4,
        color: textLight,
      );

  static TextStyle get labelLarge => GoogleFonts.montserrat(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.02,
        height: 1.4,
        color: textPrimary,
      );

  static TextStyle get labelMedium => GoogleFonts.montserrat(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.025,
        height: 1.3,
        color: textSecondary,
      );

  static TextStyle get codeStyle => GoogleFonts.jetBrainsMono(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.03,
        height: 1.4,
        color: textPrimary,
      );

  static TextStyle get buttonStyle => GoogleFonts.montserrat(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.02,
        height: 1.2,
      );

  // Node-specific text styles
  static TextStyle get nodeTextStyle => GoogleFonts.montserrat(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.01,
        height: 1.2,
        color: nodeTextColor,
      );

  static TextStyle get activeNodeTextStyle => GoogleFonts.montserrat(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.01,
        height: 1.2,
        color: activeNodeTextColor,
      );

  static ThemeData get lightTheme {
    return ThemeData(
      fontFamily: GoogleFonts.montserrat().fontFamily,
      primarySwatch: MaterialColor(0xFF6366F1, {
        50: Color(0xFFEEF2FF),
        100: Color(0xFFE0E7FF),
        200: Color(0xFFC7D2FE),
        300: Color(0xFFA5B4FC),
        400: Color(0xFF818CF8),
        500: Color(0xFF6366F1),
        600: Color(0xFF4F46E5),
        700: Color(0xFF4338CA),
        800: Color(0xFF3730A3),
        900: Color(0xFF312E81),
      }),
      scaffoldBackgroundColor: backgroundColor,
      visualDensity: VisualDensity.adaptivePlatformDensity,

      // Enhanced Typography Theme with Montserrat
      textTheme: TextTheme(
        displayLarge: displayLarge,
        displayMedium: displayMedium,
        headlineLarge: headingLarge,
        headlineMedium: headingMedium,
        headlineSmall: headingSmall,
        bodyLarge: bodyLarge,
        bodyMedium: bodyMedium,
        bodySmall: bodySmall,
        labelLarge: labelLarge,
        labelMedium: labelMedium,
      ),

      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: navbarBackground,
        foregroundColor: textPrimary,
        titleTextStyle: headingMedium.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          textStyle: buttonStyle,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),

      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Color(0xFFE5E7EB), width: 1),
        ),
        color: cardColor,
      ),
    );
  }
}
