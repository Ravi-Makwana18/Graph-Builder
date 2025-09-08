import 'package:flutter_test/flutter_test.dart';
import 'package:dynamic_tree_visualizer/main.dart';

void main() {
  testWidgets('Tree visualizer smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(MyApp());

    // Verify that the app starts with a root node.
    expect(find.text('Dynamic Tree Visualizer 🌳'), findsOneWidget);
    
    // You can add more specific tests here
  });
}