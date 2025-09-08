import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'dart:ui';
import 'dart:math' as math;
import '../models/tree_node.dart';
import '../providers/tree_provider.dart';
import '../widgets/node_widget.dart';
import '../widgets/zoom_controls.dart';
import '../utils/app_theme.dart';

class TreeCanvas extends StatefulWidget {
  const TreeCanvas({super.key});

  @override
  State<TreeCanvas> createState() => _TreeCanvasState();
}

class _TreeCanvasState extends State<TreeCanvas>
    with TickerProviderStateMixin {
  final TransformationController _transformationController = TransformationController();
  final ScrollController _horizontalScrollController = ScrollController();
  double _currentScale = 1.0;
  static const double _minScale = 0.3;
  static const double _maxScale = 3.0;
  
  late AnimationController _gridAnimationController;
  late Animation<double> _gridOpacityAnimation;

  @override
  void initState() {
    super.initState();
    _transformationController.addListener(_onTransformationChanged);
    
    // Initialize grid animation
    _gridAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _gridOpacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _gridAnimationController,
      curve: Curves.easeInOut,
    ));
    
    _gridAnimationController.forward();
  }

  @override
  void dispose() {
    _transformationController.removeListener(_onTransformationChanged);
    _transformationController.dispose();
    _horizontalScrollController.dispose();
    _gridAnimationController.dispose();
    super.dispose();
  }

  void _onTransformationChanged() {
    final Matrix4 matrix = _transformationController.value;
    setState(() {
      _currentScale = matrix.getMaxScaleOnAxis();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TreeProvider>(
      builder: (context, treeProvider, child) {
        final root = treeProvider.root;
        if (root == null) return const SizedBox.shrink();

        return LayoutBuilder(
          builder: (context, constraints) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              treeProvider.updateCanvasSize(
                constraints.maxWidth, 
                constraints.maxHeight
              );
            });

            return Container(
              width: constraints.maxWidth,
              height: constraints.maxHeight,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 25,
                    offset: const Offset(0, 15),
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  children: [
                    // Professional Background with Grid
                    Positioned.fill(
                      child: _buildProfessionalBackground(constraints),
                    ),
                    
                    // Main Interactive Viewer with Enhanced Zoom & Pan
                    Positioned.fill(
                      child: InteractiveViewer(
                        transformationController: _transformationController,
                        boundaryMargin: const EdgeInsets.all(300),
                        minScale: _minScale,
                        maxScale: _maxScale,
                        panEnabled: true,
                        scaleEnabled: true,
                        constrained: false,
                        clipBehavior: Clip.none,
                        child: SizedBox(
                          width: math.max(constraints.maxWidth * 3, 2400),
                          height: math.max(constraints.maxHeight * 2, 1200),
                          child: Stack(
                            children: [
                              // Tree Connections Layer
                              CustomPaint(
                                painter: EnhancedTreeConnectionPainter(
                                  root, 
                                  treeProvider.activeNode,
                                  _currentScale,
                                ),
                                size: Size(
                                  math.max(constraints.maxWidth * 3, 2400),
                                  math.max(constraints.maxHeight * 2, 1200),
                                ),
                              ),
                              
                              // Tree Nodes Layer
                              ..._buildEnhancedNodeWidgets(context, root, treeProvider),
                            ],
                          ),
                        ),
                      ),
                    ),
                    
                    // Floating Zoom Controls (Top Right)
                    Positioned(
                      top: 20,
                      right: 20,
                      child: FloatingZoomControls(
                        currentScale: _currentScale,
                        minScale: _minScale,
                        maxScale: _maxScale,
                        onZoomIn: _zoomIn,
                        onZoomOut: _zoomOut,
                        onZoomReset: _resetZoom,
                        onFitToScreen: () => _fitToScreen(constraints),
                      ),
                    ),
                    
                    // Enhanced Scale Indicator
                    Positioned(
                      bottom: 20,
                      left: 20,
                      child: _buildEnhancedScaleIndicator(),
                    ),
                    
                    // Professional Instructions Overlay
                    Positioned(
                      top: 20,
                      left: 20,
                      child: _buildProfessionalInstructions(),
                    ),
                    
                    // Horizontal Scroll Indicator
                    if (_shouldShowHorizontalScroll(constraints))
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: _buildHorizontalScrollIndicator(),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildProfessionalBackground(BoxConstraints constraints) {
    return AnimatedBuilder(
      animation: _gridOpacityAnimation,
      builder: (context, child) {
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFF8FAFC),
                Color(0xFFEEF2F7),
                Color(0xFFF1F5F9),
              ],
              stops: [0.0, 0.5, 1.0],
            ),
          ),
          child: CustomPaint(
            painter: ProfessionalGridPainter(
              scale: _currentScale,
              opacity: _gridOpacityAnimation.value,
            ),
            size: Size(constraints.maxWidth, constraints.maxHeight),
          ),
        );
      },
    );
  }

  Widget _buildEnhancedScaleIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.black.withOpacity(0.8),
            Colors.black.withOpacity(0.9),
          ],
        ),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.zoom_in,
            color: Colors.white,
            size: 16,
          ),
          const SizedBox(width: 8),
          Text(
            '${(_currentScale * 100).round()}%',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              fontFamily: 'Inter',
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfessionalInstructions() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryColor.withOpacity(0.95),
            AppTheme.secondaryColor.withOpacity(0.95),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.touch_app,
            color: Colors.white,
            size: 16,
          ),
          SizedBox(width: 8),
          Text(
            'Click nodes • Scroll to zoom • Drag to pan',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              fontFamily: 'Inter',
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHorizontalScrollIndicator() {
    return Container(
      height: 6,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Container(
        width: 100,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
          ),
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }

  bool _shouldShowHorizontalScroll(BoxConstraints constraints) {
    // Show horizontal scroll indicator if tree width exceeds container width
    return _currentScale > 1.5 || constraints.maxWidth < 800;
  }

  List<Widget> _buildEnhancedNodeWidgets(
    BuildContext context,
    TreeNode node,
    TreeProvider treeProvider,
  ) {
    List<Widget> widgets = [];

    // Add current node with enhanced styling
    widgets.add(
      EnhancedNodeWidget(
        key: ValueKey(node.id),
        node: node,
        isActive: treeProvider.activeNode?.id == node.id,
        scale: _currentScale,
        onTap: () => treeProvider.setActiveNode(node),
        onLongPress: () => _showEnhancedDeleteDialog(context, node, treeProvider),
      ),
    );

    // Add children recursively
    for (TreeNode child in node.children) {
      widgets.addAll(_buildEnhancedNodeWidgets(context, child, treeProvider));
    }

    return widgets;
  }

  void _zoomIn() {
    final newScale = math.min(_currentScale * 1.3, _maxScale);
    _animateToScale(newScale);
  }

  void _zoomOut() {
    final newScale = math.max(_currentScale / 1.3, _minScale);
    _animateToScale(newScale);
  }

  void _resetZoom() {
    _animateToScale(1.0);
  }

  void _fitToScreen(BoxConstraints constraints) {
    _animateToScale(0.8);
  }

  void _animateToScale(double targetScale) {
    final currentMatrix = _transformationController.value;
    final currentTranslation = currentMatrix.getTranslation();
    
    final targetMatrix = Matrix4.identity()
      ..translate(currentTranslation.x, currentTranslation.y)
      ..scale(targetScale);
    
    // Animate the transformation
    final animation = Matrix4Tween(
      begin: currentMatrix,
      end: targetMatrix,
    ).animate(CurvedAnimation(
      parent: AnimationController(
        duration: const Duration(milliseconds: 400),
        vsync: this,
      )..forward(),
      curve: Curves.easeInOut,
    ));
    
    animation.addListener(() {
      _transformationController.value = animation.value;
    });
  }

  void _showEnhancedDeleteDialog(
    BuildContext context,
    TreeNode node,
    TreeProvider treeProvider,
  ) {
    if (node.isRoot) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _buildEnhancedDeleteDialog(context, node, treeProvider),
    );
  }

  Widget _buildEnhancedDeleteDialog(
    BuildContext context,
    TreeNode node,
    TreeProvider treeProvider,
  ) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      elevation: 25,
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              Color(0xFFF8FAFC),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppTheme.accentColor.withOpacity(0.2),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 30,
              offset: const Offset(0, 15),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Warning Icon
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.accentColor,
                    AppTheme.accentColor.withOpacity(0.8),
                  ],
                ),
                borderRadius: BorderRadius.circular(50),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.accentColor.withOpacity(0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.delete_forever,
                color: Colors.white,
                size: 32,
              ),
            ),
            
            const SizedBox(height: 20),
            
            Text(
              'Delete Node?',
              style: AppTheme.heading2.copyWith(
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
            
            const SizedBox(height: 12),
            
            Text(
              'Are you sure you want to delete node "${node.label}"?',
              textAlign: TextAlign.center,
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.textSecondary,
                height: 1.5,
              ),
            ),
            
            if (node.children.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.accentColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'This will also delete ${node.children.length} child node(s)',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.accentColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            
            const SizedBox(height: 24),
            
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: Colors.grey.shade300,
                          width: 1.5,
                        ),
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: AppTheme.bodyMedium.copyWith(
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(width: 12),
                
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      treeProvider.deleteNode(node);
                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentColor,
                      foregroundColor: Colors.white,
                      elevation: 8,
                      shadowColor: AppTheme.accentColor.withOpacity(0.4),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Delete',
                      style: AppTheme.bodyMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Professional Grid Painter
class ProfessionalGridPainter extends CustomPainter {
  final double scale;
  final double opacity;

  ProfessionalGridPainter({
    required this.scale,
    required this.opacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const baseSpacing = 40.0;
    final adjustedSpacing = baseSpacing * math.max(0.5, math.min(2.0, scale));
    final gridOpacity = (0.15 * opacity * (1.0 / math.max(1.0, scale * 0.8))).clamp(0.02, 0.15);
    
    // Main grid
    final mainGridPaint = Paint()
      ..color = AppTheme.primaryColor.withOpacity(gridOpacity)
      ..strokeWidth = 1.0;
    
    // Secondary grid (finer)
    final secondaryGridPaint = Paint()
      ..color = AppTheme.secondaryColor.withOpacity(gridOpacity * 0.5)
      ..strokeWidth = 0.5;
    
    // Draw secondary grid (finer spacing)
    final fineSpacing = adjustedSpacing / 4;
    for (double i = 0; i < size.width; i += fineSpacing) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i, size.height),
        secondaryGridPaint,
      );
    }
    for (double i = 0; i < size.height; i += fineSpacing) {
      canvas.drawLine(
        Offset(0, i),
        Offset(size.width, i),
        secondaryGridPaint,
      );
    }
    
    // Draw main grid
    for (double i = 0; i < size.width; i += adjustedSpacing) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i, size.height),
        mainGridPaint,
      );
    }
    for (double i = 0; i < size.height; i += adjustedSpacing) {
      canvas.drawLine(
        Offset(0, i),
        Offset(size.width, i),
        mainGridPaint,
      );
    }
    
    // Add subtle corner highlights
    final highlightPaint = Paint()
      ..color = AppTheme.primaryColor.withOpacity(0.03 * opacity)
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(
      Offset(size.width * 0.1, size.height * 0.1),
      30 * scale,
      highlightPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.9, size.height * 0.9),
      40 * scale,
      highlightPaint,
    );
  }

  @override
  bool shouldRepaint(covariant ProfessionalGridPainter oldDelegate) {
    return oldDelegate.scale != scale || oldDelegate.opacity != opacity;
  }
}

// Enhanced Tree Connection Painter
class EnhancedTreeConnectionPainter extends CustomPainter {
  final TreeNode root;
  final TreeNode? activeNode;
  final double scale;

  EnhancedTreeConnectionPainter(this.root, this.activeNode, this.scale);

  @override
  void paint(Canvas canvas, Size size) {
    _drawEnhancedConnections(canvas, root);
  }

  void _drawEnhancedConnections(Canvas canvas, TreeNode parentNode) {
    for (TreeNode child in parentNode.children) {
      if (child.parent?.id == parentNode.id) {
        _drawProfessionalConnection(canvas, parentNode, child);
      }
      _drawEnhancedConnections(canvas, child);
    }
  }

  void _drawProfessionalConnection(Canvas canvas, TreeNode parent, TreeNode child) {
    final startPoint = Offset(parent.x, parent.y + 40);
    final endPoint = Offset(child.x, child.y - 40);
    
    final isActive = parent.id == activeNode?.id || child.id == activeNode?.id;
    final strokeWidth = isActive ? 4.0 : 3.0;
    
    // Shadow layer
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.15)
      ..strokeWidth = strokeWidth + 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    
    // Main connection
    final paint = Paint()
      ..shader = LinearGradient(
        colors: isActive 
          ? [AppTheme.primaryColor, AppTheme.secondaryColor]
          : [AppTheme.primaryColor.withOpacity(0.8), AppTheme.primaryColor.withOpacity(0.6)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromPoints(startPoint, endPoint))
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    // Create smooth curved path
    final controlPoint1 = Offset(parent.x, parent.y + 80);
    final controlPoint2 = Offset(child.x, child.y - 80);
    
    final path = Path()
      ..moveTo(startPoint.dx, startPoint.dy)
      ..cubicTo(
        controlPoint1.dx, controlPoint1.dy,
        controlPoint2.dx, controlPoint2.dy,
        endPoint.dx, endPoint.dy,
      );
    
    // Draw shadow first
    final shadowPath = Path()
      ..moveTo(startPoint.dx + 2, startPoint.dy + 2)
      ..cubicTo(
        controlPoint1.dx + 2, controlPoint1.dy + 2,
        controlPoint2.dx + 2, controlPoint2.dy + 2,
        endPoint.dx + 2, endPoint.dy + 2,
      );
    canvas.drawPath(shadowPath, shadowPaint);
    
    // Draw main connection
    canvas.drawPath(path, paint);
    
    // Add glow effect for active connections
    if (isActive) {
      final glowPaint = Paint()
        ..color = AppTheme.primaryColor.withOpacity(0.3)
        ..strokeWidth = strokeWidth + 8
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      
      canvas.drawPath(path, glowPaint);
    }
    
    // Connection points
    _drawConnectionPoints(canvas, startPoint, endPoint, isActive);
  }

  void _drawConnectionPoints(Canvas canvas, Offset start, Offset end, bool isActive) {
    final pointPaint = Paint()
      ..color = isActive 
        ? AppTheme.primaryColor
        : AppTheme.primaryColor.withOpacity(0.8)
      ..style = PaintingStyle.fill;
    
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.2)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    
    final radius = isActive ? 4.0 : 3.0;
    
    // Draw shadows
    canvas.drawCircle(Offset(start.dx + 1, start.dy + 1), radius, shadowPaint);
    canvas.drawCircle(Offset(end.dx + 1, end.dy + 1), radius, shadowPaint);
    
    // Draw points
    canvas.drawCircle(start, radius, pointPaint);
    canvas.drawCircle(end, radius, pointPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}