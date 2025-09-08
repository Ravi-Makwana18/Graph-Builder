import 'package:uuid/uuid.dart';
import 'package:logger/logger.dart';

final logger = Logger();

class TreeNode {
  final String id; // Unique identifier using UUID
  final String label; // Display label (can be same for different nodes)
  final List<TreeNode> _children = []; // Private children list
  TreeNode? _parent; // Private parent reference

  // Position for rendering
  double x;
  double y;

  // Animation properties
  double scale;
  double opacity;

  // Static UUID generator
  static const Uuid _uuid = Uuid();

  TreeNode({
    String? id, // Optional ID - will generate if not provided
    required this.label,
    this.x = 0,
    this.y = 0,
    this.scale = 1.0,
    this.opacity = 1.0,
  }) : id = id ?? _uuid.v4(); // Generate unique ID if not provided

  // Getters
  List<TreeNode> get children => List.unmodifiable(_children);
  TreeNode? get parent => _parent;
  bool get isRoot => _parent == null;
  bool get isLeaf => _children.isEmpty;

  int get depth {
    if (isRoot) return 0;
    return _parent!.depth + 1;
  }

  // Safe method to add child (ensures single parent and unique nodes)
  bool addChild(TreeNode child) {
    // Prevent adding child to itself
    if (child.id == id) {
      logger.w('Cannot add node as child of itself');
      return false;
    }

    // Prevent cycles
    if (_wouldCreateCycle(child)) {
      logger.w('Adding child would create a cycle');
      return false;
    }

    // Remove child from current parent if it has one
    if (child._parent != null) {
      child._parent!.removeChild(child);
    }

    // Set new parent-child relationship
    child._parent = this;
    _children.add(child);

    logger.i('Added child ${child.label} (ID: ${child.id}) to parent ${this.label} (ID: ${this.id})');
    return true;
  }

  // Safe method to remove child
  bool removeChild(TreeNode child) {
    if (_children.contains(child)) {
      _children.remove(child);
      child._parent = null;
      logger.i('Removed child ${child.label} (ID: ${child.id}) from parent ${this.label} (ID: ${this.id})');
      return true;
    }
    return false;
  }

  // Check if adding a child would create a cycle
  bool _wouldCreateCycle(TreeNode potentialChild) {
    TreeNode? current = _parent;
    while (current != null) {
      if (current.id == potentialChild.id) {
        return true;
      }
      current = current._parent;
    }
    return false;
  }

  // Get all descendants
  List<TreeNode> getAllDescendants() {
    List<TreeNode> descendants = [];
    for (TreeNode child in _children) {
      descendants.add(child);
      descendants.addAll(child.getAllDescendants());
    }
    return descendants;
  }

  // Find node by ID in this subtree
  TreeNode? findNodeById(String nodeId) {
    if (this.id == nodeId) return this;

    for (TreeNode child in _children) {
      TreeNode? found = child.findNodeById(nodeId);
      if (found != null) return found;
    }

    return null;
  }

  // Validate tree structure (no cycles, unique IDs)
  bool isValidTree() {
    Set<String> visitedIds = {};
    return _validateTreeStructure(visitedIds);
  }

  bool _validateTreeStructure(Set<String> visitedIds) {
    // Check for duplicate IDs
    if (visitedIds.contains(this.id)) {
      logger.e('Duplicate node ID found: ${this.id}');
      return false;
    }
    visitedIds.add(this.id);

    // Validate all children
    for (TreeNode child in _children) {
      // Verify parent-child relationship is bidirectional
      if (child._parent != this) {
        logger.e('Child ${child.id} has incorrect parent reference');
        return false;
      }

      // Recursively validate children
      if (!child._validateTreeStructure(visitedIds)) {
        return false;
      }
    }

    return true;
  }

  // Create a deep copy with new IDs
  TreeNode copyWithNewIds() {
    TreeNode newNode = TreeNode(
      label: this.label,
      x: this.x,
      y: this.y,
      scale: this.scale,
      opacity: this.opacity,
    );

    for (TreeNode child in _children) {
      newNode.addChild(child.copyWithNewIds());
    }

    return newNode;
  }

  // Debug method to print tree structure
  void printTree([int indent = 0]) {
    String indentStr = '  ' * indent;
    logger.d('${indentStr}Node: ${this.label} (ID: ${this.id.substring(0, 8)}...) - Children: ${_children.length}');

    for (TreeNode child in _children) {
      child.printTree(indent + 1);
    }
  }

  @override
  String toString() {
    return 'TreeNode(id: ${id.substring(0, 8)}..., label: $label, children: ${_children.length})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TreeNode && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}