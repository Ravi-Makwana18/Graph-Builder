import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dynamic_tree_visualizer/main.dart';

void main() {
  testWidgets('Tree visualizer app starts without errors',
      (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const GraphBuilderApp());

    // Verify that the app starts without crashing and has a MaterialApp
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);
  });
}
