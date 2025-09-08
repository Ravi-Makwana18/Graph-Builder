import 'package:flutter/material.dart';

class AppConstants {
  // Colors
  static const Color primaryColor = Colors.blue;
  static const Color secondaryColor = Colors.blueAccent;
  static const Color backgroundColor = Colors.white;
  static const Color nodeColor = Colors.white;
  static const Color activeNodeColor = Colors.blue;
  static const Color connectionColor = Colors.grey;

  // Dimensions
  static const double nodeRadius = 30.0;
  static const double nodeDiameter = 60.0;
  static const double levelHeight = 120.0;
  static const double minHorizontalSpacing = 80.0;
  static const double maxTreeDepth = 100.0;

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 500);
  static const Duration longAnimation = Duration(milliseconds: 800);

  // Text Styles
  static const TextStyle nodeTextStyle = TextStyle(
    fontWeight: FontWeight.bold,
    fontSize: 16,
  );

  static const TextStyle instructionTitleStyle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle instructionSubtitleStyle = TextStyle(
    fontWeight: FontWeight.bold,
    fontSize: 16,
  );
}