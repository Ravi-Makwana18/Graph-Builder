import 'dart:math';
import '../models/tree_node.dart';

class TreeService {
  static const double nodeRadius = 35.0;
  static const double levelHeight = 90.0;
  static const double minHorizontalSpacing = 80.0;

  void calculateLayout(TreeNode root, {double canvasWidth = 400, double canvasHeight = 600}) {
    print('Calculating layout for tree with ${_countNodes(root)} nodes');
    
    // Step 1: Calculate subtree widths for proper spacing
    Map<String, double> subtreeWidths = {}; // Use node ID as key
    _calculateSubtreeWidths(root, subtreeWidths);
    
    // Step 2: Position root at center top
    root.x = canvasWidth / 2;
    root.y = 80;
    
    // Step 3: Position all nodes using proper tree layout
    _positionSubtree(root, subtreeWidths, canvasWidth / 2, 80);
    
    // Step 4: Center the entire tree horizontally
    _centerTree(root, canvasWidth);
    
    print('Layout calculation complete');
  }

  // Calculate the width needed for each subtree using node IDs
  void _calculateSubtreeWidths(TreeNode node, Map<String, double> widths) {
    if (node.children.isEmpty) {
      widths[node.id] = minHorizontalSpacing;
      return;
    }

    // First calculate widths for all children
    for (TreeNode child in node.children) {
      _calculateSubtreeWidths(child, widths);
    }

    // Calculate this node's subtree width
    double totalChildWidth = 0;
    for (TreeNode child in node.children) {
      totalChildWidth += widths[child.id]!;
    }

    // Minimum width is either sum of children or minimum spacing
    widths[node.id] = max(totalChildWidth, minHorizontalSpacing);
  }

  // Position nodes using calculated subtree widths
  void _positionSubtree(TreeNode node, Map<String, double> widths, double centerX, double currentY) {
    node.x = centerX;
    node.y = currentY;

    if (node.children.isEmpty) return;

    // Calculate positions for children
    double totalWidth = 0;
    for (TreeNode child in node.children) {
      totalWidth += widths[child.id]!;
    }

    // Start position for children
    double startX = centerX - (totalWidth / 2);
    double currentX = startX;
    double childY = currentY + levelHeight;

    // Position each child
    for (TreeNode child in node.children) {
      double childWidth = widths[child.id]!;
      double childCenterX = currentX + (childWidth / 2);
      
      // Recursively position the child and its subtree
      _positionSubtree(child, widths, childCenterX, childY);
      
      currentX += childWidth;
    }
  }

  // Center the entire tree in the canvas
  void _centerTree(TreeNode root, double canvasWidth) {
    List<TreeNode> allNodes = [];
    _collectAllNodes(root, allNodes);
    
    if (allNodes.isEmpty) return;
    
    // Find bounds
    double minX = allNodes.map((n) => n.x).reduce(min);
    double maxX = allNodes.map((n) => n.x).reduce(max);
    
    // Calculate centering offset
    double currentCenter = (minX + maxX) / 2;
    double desiredCenter = canvasWidth / 2;
    double offset = desiredCenter - currentCenter;
    
    // Apply offset to all nodes
    for (TreeNode node in allNodes) {
      node.x += offset;
    }
  }

  void _collectAllNodes(TreeNode node, List<TreeNode> nodes) {
    nodes.add(node);
    for (TreeNode child in node.children) {
      _collectAllNodes(child, nodes);
    }
  }

  int _countNodes(TreeNode node) {
    int count = 1;
    for (TreeNode child in node.children) {
      count += _countNodes(child);
    }
    return count;
  }
}