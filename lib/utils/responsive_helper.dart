import 'package:flutter/material.dart';

class ResponsiveHelper {
  // Breakpoints
  static const double mobileBreakpoint = 480;
  static const double mobileLargeBreakpoint = 600;
  static const double tabletBreakpoint = 768;
  static const double tabletLargeBreakpoint = 1024;
  static const double desktopBreakpoint = 1200;

  // Device type detection
  static bool isMobile(double width) => width < mobileBreakpoint;
  static bool isMobileLarge(double width) => width >= mobileBreakpoint && width < mobileLargeBreakpoint;
  static bool isTablet(double width) => width >= mobileLargeBreakpoint && width < tabletLargeBreakpoint;
  static bool isDesktop(double width) => width >= tabletLargeBreakpoint;

  // Simplified device checks
  static bool isSmallDevice(double width) => width < mobileLargeBreakpoint;
  static bool isMediumDevice(double width) => width >= mobileLargeBreakpoint && width < tabletLargeBreakpoint;
  static bool isLargeDevice(double width) => width >= tabletLargeBreakpoint;

  // Responsive text scaling
  static double getTextScaleFactor(double width) {
    if (width < mobileBreakpoint) return 0.85;
    if (width < mobileLargeBreakpoint) return 0.9;
    if (width < tabletBreakpoint) return 0.95;
    if (width < tabletLargeBreakpoint) return 1.0;
    return 1.0;
  }

  // Responsive padding
  static EdgeInsets getHorizontalPadding(double width) {
    if (width < mobileBreakpoint) return const EdgeInsets.symmetric(horizontal: 12);
    if (width < mobileLargeBreakpoint) return const EdgeInsets.symmetric(horizontal: 16);
    if (width < tabletBreakpoint) return const EdgeInsets.symmetric(horizontal: 20);
    if (width < tabletLargeBreakpoint) return const EdgeInsets.symmetric(horizontal: 32);
    return const EdgeInsets.symmetric(horizontal: 48);
  }

  static EdgeInsets getVerticalPadding(double width) {
    if (width < mobileBreakpoint) return const EdgeInsets.symmetric(vertical: 16);
    if (width < mobileLargeBreakpoint) return const EdgeInsets.symmetric(vertical: 20);
    if (width < tabletBreakpoint) return const EdgeInsets.symmetric(vertical: 24);
    if (width < tabletLargeBreakpoint) return const EdgeInsets.symmetric(vertical: 32);
    return const EdgeInsets.symmetric(vertical: 40);
  }

  static EdgeInsets getSectionPadding(double width) {
    if (width < mobileBreakpoint) return const EdgeInsets.symmetric(horizontal: 12, vertical: 20);
    if (width < mobileLargeBreakpoint) return const EdgeInsets.symmetric(horizontal: 16, vertical: 24);
    if (width < tabletBreakpoint) return const EdgeInsets.symmetric(horizontal: 20, vertical: 32);
    if (width < tabletLargeBreakpoint) return const EdgeInsets.symmetric(horizontal: 32, vertical: 40);
    return const EdgeInsets.symmetric(horizontal: 48, vertical: 48);
  }

  // Responsive font sizes
  static double getDisplayFontSize(double width) {
    if (width < mobileBreakpoint) return 28;
    if (width < mobileLargeBreakpoint) return 32;
    if (width < tabletBreakpoint) return 36;
    if (width < tabletLargeBreakpoint) return 42;
    return 48;
  }

  static double getHeadingFontSize(double width) {
    if (width < mobileBreakpoint) return 20;
    if (width < mobileLargeBreakpoint) return 22;
    if (width < tabletBreakpoint) return 24;
    if (width < tabletLargeBreakpoint) return 26;
    return 28;
  }

  static double getBodyFontSize(double width) {
    if (width < mobileBreakpoint) return 13;
    if (width < mobileLargeBreakpoint) return 14;
    if (width < tabletBreakpoint) return 15;
    if (width < tabletLargeBreakpoint) return 16;
    return 16;
  }

  // Responsive spacing
  static double getSpacing(double width, double baseSpacing) {
    if (width < mobileBreakpoint) return baseSpacing * 0.6;
    if (width < mobileLargeBreakpoint) return baseSpacing * 0.75;
    if (width < tabletBreakpoint) return baseSpacing * 0.85;
    if (width < tabletLargeBreakpoint) return baseSpacing * 0.95;
    return baseSpacing;
  }

  // Grid columns
  static int getGridColumns(double width, {int maxColumns = 4}) {
    if (width < mobileBreakpoint) return 1;
    if (width < mobileLargeBreakpoint) return 1;
    if (width < tabletBreakpoint) return 2;
    if (width < tabletLargeBreakpoint) return maxColumns == 4 ? 2 : maxColumns;
    return maxColumns;
  }

  // Aspect ratios
  static double getCardAspectRatio(double width) {
    if (width < mobileBreakpoint) return 3.5;
    if (width < mobileLargeBreakpoint) return 3.2;
    if (width < tabletBreakpoint) return 1.6;
    if (width < tabletLargeBreakpoint) return 1.3;
    return 1.0;
  }

  // Button sizing
  static Size getButtonSize(double width, {bool isSecondary = false}) {
    if (width < mobileLargeBreakpoint) {
      return const Size(double.infinity, 48);
    }
    return Size(isSecondary ? 140 : 160, 48);
  }

  // Container constraints
  static BoxConstraints getContentConstraints(double width) {
    if (width < tabletLargeBreakpoint) {
      return BoxConstraints(maxWidth: width * 0.95);
    }
    return const BoxConstraints(maxWidth: 1200);
  }
}