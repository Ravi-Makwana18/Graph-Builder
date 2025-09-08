import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../models/tree_node.dart';
import '../services/tree_service.dart';

class TreeProvider extends ChangeNotifier {
  TreeNode? _root;
  TreeNode? _activeNode;
  int _labelCounter = 1;
  final TreeService _treeService = TreeService();
  double _canvasWidth = 400;
  double _canvasHeight = 600;

  // Getters
  TreeNode? get root => _root;
  TreeNode? get activeNode => _activeNode;
  int get nodeCount => _root != null ? _countNodes(_root!) : 0;

  void updateCanvasSize(double width, double height) {
    if (_canvasWidth != width || _canvasHeight != height) {
      _canvasWidth = width;
      _canvasHeight = height;
      if (_root != null) {
        _recalculateLayout();
      }
    }
  }

  void initializeTree() {
    _root = TreeNode(label: '1');
    _activeNode = _root;
    _labelCounter = 2;
    
    print('Initialized tree with root: ${_root!}');
    _recalculateLayout();
  }

    void setActiveNode(TreeNode? node) {
      if (_activeNode?.id != node?.id) {
        _activeNode = node;
        print('Set active node: $node');
        notifyListeners();
      }
  }

  void addChildToActiveNode() {
    if (_activeNode == null) {
      print('Error: No active node selected');
      return;
    }
    
    final newChild = TreeNode(
      label: _labelCounter.toString(),
    );
    
    print('Creating new child: ${newChild}');
    
    bool success = _activeNode!.addChild(newChild);
    
    if (success) {
      _labelCounter++;
      
      if (!_root!.isValidTree()) {
        print('ERROR: Tree structure is invalid after adding child!');
        _root!.printTree();
      } else {
        print('Tree structure is valid');
      }
      
      _recalculateLayout();
    } else {
      print('Failed to add child to active node');
    }
  }

  void deleteNode(TreeNode nodeToDelete) {
    if (nodeToDelete.isRoot) {
      print('Cannot delete root node');
      return;
    }

    final parent = nodeToDelete.parent!;
    print('Deleting node: ${nodeToDelete} from parent: ${parent}');
    
    List<TreeNode> descendants = nodeToDelete.getAllDescendants();
    
    bool success = parent.removeChild(nodeToDelete);
    
    if (success) {
      if (_activeNode?.id == nodeToDelete.id || 
          descendants.any((desc) => desc.id == _activeNode?.id)) {
        _activeNode = parent;
        print('Set parent as new active node: ${parent}');
      }
      
      _recalculateLayout();
    }
  }

  TreeNode? findNodeById(String nodeId) {
    return _root?.findNodeById(nodeId);
  }

  void _recalculateLayout() {
    if (_root != null) {
      _treeService.calculateLayout(
        _root!, 
        canvasWidth: _canvasWidth, 
        canvasHeight: _canvasHeight
      );
      notifyListeners();
    }
  }

  int _countNodes(TreeNode node) {
    int count = 1;
    for (TreeNode child in node.children) {
      count += _countNodes(child);
    }
    return count;
  }

  int getMaxDepth() {
    if (_root == null) return 0;
    return _getNodeMaxDepth(_root!);
  }

  int _getNodeMaxDepth(TreeNode node) {
    if (node.children.isEmpty) return node.depth;
    
    int maxDepth = node.depth;
    for (TreeNode child in node.children) {
      maxDepth = math.max(maxDepth, _getNodeMaxDepth(child));
    }
    return maxDepth;
  }

  void reset() {
    print('Resetting tree');
    _labelCounter = 1;
    initializeTree();
  }

  void printTreeStructure() {
    print('\n=== Tree Structure ===');
    _root?.printTree();
    print('======================\n');
  }

  void validateAndPrintTree() {
    if (_root != null) {
      bool isValid = _root!.isValidTree();
      print('Tree is valid: $isValid');
      if (!isValid) {
        printTreeStructure();
      }
    }
  }

  void removeNode(TreeNode node) {}
}