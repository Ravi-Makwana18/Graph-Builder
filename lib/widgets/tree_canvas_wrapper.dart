import 'package:flutter/material.dart';
import 'tree_canvas.dart';

class TreeCanvasWrapper extends StatefulWidget {
  const TreeCanvasWrapper({super.key});

  @override
  State<TreeCanvasWrapper> createState() => _TreeCanvasWrapperState();
}

class _TreeCanvasWrapperState extends State<TreeCanvasWrapper> {
  final GlobalKey<_TreeCanvasState> _canvasKey = GlobalKey<_TreeCanvasState>();

  @override
  Widget build(BuildContext context) {
    return TreeCanvas(key: _canvasKey);
  }

  // Public methods to control the canvas
  void zoomIn() => _canvasKey.currentState?.zoomIn();
  void zoomOut() => _canvasKey.currentState?.zoomOut();
  void fitToScreen() => _canvasKey.currentState?.fitToScreen();
  void resetView() => _canvasKey.currentState?.resetView();
}

class _TreeCanvasState extends State<TreeCanvas> {
  void zoomIn() {}
  void zoomOut() {}
  void fitToScreen() {}
  void resetView() {}

  @override
  Widget build(BuildContext context) {
    return Container(); // Replace with actual TreeCanvas implementation
  }
}