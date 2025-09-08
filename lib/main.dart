import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:provider/provider.dart';
import 'package:logger/logger.dart';
import 'providers/tree_provider.dart';
import 'screens/home_screen.dart';
import 'utils/app_theme.dart';
import 'package:flutter/foundation.dart' show kDebugMode;

final logger = Logger();

void main() {
  // Configure logger for different environments
  Logger.level = kDebugMode ? Level.debug : Level.error;

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => TreeProvider(),
      child: MaterialApp(
        title: 'Dynamic Tree Visualizer - By Ravi Makwana',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: HomeScreen(),
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              // Responsive text scaling based on screen size
              textScaler: TextScaler.linear(_getTextScaleFactor(context)),
            ),
            child: ScrollConfiguration(
              behavior: const CustomScrollBehavior(),
              child: child!,
            ),
          );
        },
      ),
    );
  }

  double _getTextScaleFactor(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 480) return 0.85; // Very small phones
    if (width < 600) return 0.9; // Small phones
    if (width < 768) return 0.95; // Large phones
    if (width < 1024) return 1.0; // Tablets
    return 1.0; // Desktop
  }
}

// Custom ScrollBehavior for better cross-platform experience
class CustomScrollBehavior extends ScrollBehavior {
  const CustomScrollBehavior();

  @override
  Widget buildScrollbar(
      BuildContext context, Widget child, ScrollableDetails details) {
    // Show scrollbars only on desktop platforms
    switch (getPlatform(context)) {
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        return Scrollbar(
          controller: details.controller,
          child: child,
        );
      case TargetPlatform.android:
      case TargetPlatform.fuchsia:
      case TargetPlatform.iOS:
        return child; // No scrollbars on mobile
    }
  }

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.trackpad,
      };

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    switch (getPlatform(context)) {
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return const BouncingScrollPhysics();
      case TargetPlatform.android:
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
        return const ClampingScrollPhysics();
    }
  }
}
