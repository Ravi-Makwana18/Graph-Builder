import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'dart:ui';
import 'dart:math' as math;
import '../models/tree_node.dart';
import '../providers/tree_provider.dart';
import '../widgets/enhanced_node_widget.dart';
import '../widgets/floating_zoom_controls.dart';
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
  static const double _minScale = 0.2;
  static const double _maxScale = 4.0;
  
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
            // Responsive breakpoints
            final screenWidth = MediaQuery.of(context).size.width;
            final isMobile = screenWidth < 600;
            final isTablet = screenWidth >= 600 && screenWidth < 1024;
            
            // Responsive dimensions
            final borderRadius = isMobile ? 16.0 : (isTablet ? 20.0 : 24.0);
            final padding = isMobile ? 8.0 : (isTablet ? 12.0 : 16.0);
            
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
                borderRadius: BorderRadius.circular(borderRadius),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isMobile ? 0.05 : 0.08),
                    blurRadius: isMobile ? 15 : 25,
                    offset: Offset(0, isMobile ? 8 : 15),
                    spreadRadius: isMobile ? 1 : 2,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(borderRadius),
                child: Stack(
                  children: [
                    // Professional Background with Grid
                    Positioned.fill(
                      child: _buildResponsiveBackground(constraints, isMobile, isTablet),
                    ),
                    
                    // Main Interactive Viewer with Enhanced Zoom & Pan
                    Positioned.fill(
                      child: InteractiveViewer(
                        transformationController: _transformationController,
                        boundaryMargin: EdgeInsets.all(isMobile ? 200 : 300),
                        minScale: _minScale,
                        maxScale: _maxScale,
                        panEnabled: true,
                        scaleEnabled: true,
                        constrained: false,
                        clipBehavior: Clip.none,
                        child: SizedBox(
                          width: math.max(constraints.maxWidth * (isMobile ? 2 : 3), isMobile ? 1200 : 2400),
                          height: math.max(constraints.maxHeight * 2, isMobile ? 800 : 1200),
                          child: Stack(
                            children: [
                              // Tree Connections Layer
                              CustomPaint(
                                painter: ResponsiveTreeConnectionPainter(
                                  root, 
                                  treeProvider.activeNode,
                                  _currentScale,
                                  isMobile,
                                ),
                                size: Size(
                                  math.max(constraints.maxWidth * (isMobile ? 2 : 3), isMobile ? 1200 : 2400),
                                  math.max(constraints.maxHeight * 2, isMobile ? 800 : 1200),
                                ),
                              ),
                              
                              // Tree Nodes Layer
                              ..._buildResponsiveNodeWidgets(context, root, treeProvider, isMobile, isTablet),
                            ],
                          ),
                        ),
                      ),
                    ),
                    
                    // Responsive Zoom Controls
                    if (!isMobile) // Hide on mobile to save space
                      Positioned(
                        top: padding,
                        right: padding,
                        child: FloatingZoomControls(
                          currentScale: _currentScale,
                          minScale: _minScale,
                          maxScale: _maxScale,
                          onZoomIn: _zoomIn,
                          onZoomOut: _zoomOut,
                          onZoomReset: _resetZoom,
                          onFitToScreen: () => _fitToScreen(constraints),
                          isMobile: isMobile,
                          isTablet: isTablet,
                        ),
                      ),
                    
                    // Mobile Zoom Controls (Bottom)
                    if (isMobile)
                      Positioned(
                        bottom: 10,
                        right: 10,
                        child: _buildMobileZoomControls(),
                      ),
                    
                    // Responsive Scale Indicator
                    Positioned(
                      bottom: padding,
                      left: padding,
                      child: _buildResponsiveScaleIndicator(isMobile),
                    ),
                    
                    // Responsive Instructions Overlay
                    if (!isMobile) // Hide on mobile to save space
                      Positioned(
                        top: padding,
                        left: padding,
                        child: _buildResponsiveInstructions(isMobile, isTablet),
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

  Widget _buildResponsiveBackground(BoxConstraints constraints, bool isMobile, bool isTablet) {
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
            painter: ResponsiveGridPainter(
              scale: _currentScale,
              opacity: _gridOpacityAnimation.value,
              isMobile: isMobile,
              isTablet: isTablet,
            ),
            size: Size(constraints.maxWidth, constraints.maxHeight),
          ),
        );
      },
    );
  }

  Widget _buildMobileZoomControls() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildMobileZoomButton(Icons.remove, _currentScale > _minScale ? _zoomOut : null),
          Container(width: 1, height: 30, color: Colors.grey.shade300),
          _buildMobileZoomButton(Icons.add, _currentScale < _maxScale ? _zoomIn : null),
          Container(width: 1, height: 30, color: Colors.grey.shade300),
          _buildMobileZoomButton(Icons.fit_screen, () => _fitToScreen(MediaQuery.of(context).size)),
        ],
      ),
    );
  }

  Widget _buildMobileZoomButton(IconData icon, VoidCallback? onPressed) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(12),
          child: Icon(
            icon,
            size: 20,
            color: onPressed != null ? AppTheme.primaryColor : Colors.grey,
          ),
        ),
      ),
    );
  }

  Widget _buildResponsiveScaleIndicator(bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : 16, 
        vertical: isMobile ? 8 : 10
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.black.withOpacity(0.8),
            Colors.black.withOpacity(0.9),
          ],
        ),
        borderRadius: BorderRadius.circular(isMobile ? 20 : 25),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: isMobile ? 10 : 15,
            offset: Offset(0, isMobile ? 4 : 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.zoom_in,
            color: Colors.white,
            size: isMobile ? 14 : 16,
          ),
          const SizedBox(width: 6),
          Text(
            '${(_currentScale * 100).round()}%',
            style: TextStyle(
              color: Colors.white,
              fontSize: isMobile ? 11 : 13,
              fontWeight: FontWeight.w700,
              fontFamily: 'Inter',
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResponsiveInstructions(bool isMobile, bool isTablet) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 14 : 16, 
        vertical: isTablet ? 10 : 12
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryColor.withOpacity(0.95),
            AppTheme.secondaryColor.withOpacity(0.95),
          ],
        ),
        borderRadius: BorderRadius.circular(isTablet ? 10 : 12),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.3),
            blurRadius: isTablet ? 12 : 15,
            offset: Offset(0, isTablet ? 6 : 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.touch_app,
            color: Colors.white,
            size: isTablet ? 14 : 16,
          ),
          const SizedBox(width: 6),
          Text(
            isTablet ? 'Tap • Pinch • Drag' : 'Click nodes • Scroll to zoom • Drag to pan',
            style: TextStyle(
              color: Colors.white,
              fontSize: isTablet ? 11 : 12,
              fontWeight: FontWeight.w600,
              fontFamily: 'Inter',
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildResponsiveNodeWidgets(
    BuildContext context,
    TreeNode node,
    TreeProvider treeProvider,
    bool isMobile,
    bool isTablet,
  ) {
    List<Widget> widgets = [];

    widgets.add(
      EnhancedNodeWidget(
        key: ValueKey(node.id),
        node: node,
        isActive: treeProvider.activeNode?.id == node.id,
        scale: _currentScale,
        isMobile: isMobile,
        isTablet: isTablet,
        onTap: () => treeProvider.setActiveNode(node),
        onLongPress: () => _showResponsiveDeleteDialog(context, node, treeProvider, isMobile),
      ),
    );

    for (TreeNode child in node.children) {
      widgets.addAll(_buildResponsiveNodeWidgets(context, child, treeProvider, isMobile, isTablet));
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

  void _fitToScreen(dynamic constraints) {
    final screenWidth = MediaQuery.of(context).size.width;
    final targetScale = screenWidth < 600 ? 0.6 : 0.8;
    _animateToScale(targetScale);
  }

  void _animateToScale(double targetScale) {
    final currentMatrix = _transformationController.value;
    final currentTranslation = currentMatrix.getTranslation();
    
    final targetMatrix = Matrix4.identity()
      ..translate(currentTranslation.x, currentTranslation.y)
      ..scale(targetScale);
    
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

  void _showResponsiveDeleteDialog(
    BuildContext context,
    TreeNode node,
    TreeProvider treeProvider,
    bool isMobile,
  ) {
    if (node.isRoot) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _buildResponsiveDeleteDialog(context, node, treeProvider, isMobile),
    );
  }

  Widget _buildResponsiveDeleteDialog(
    BuildContext context,
    TreeNode node,
    TreeProvider treeProvider,
    bool isMobile,
  ) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isMobile ? 16 : 20),
      ),
      elevation: 25,
      backgroundColor: Colors.transparent,
      child: Container(
        padding: EdgeInsets.all(isMobile ? 20 : 28),
        margin: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 0),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              Color(0xFFF8FAFC),
            ],
          ),
          borderRadius: BorderRadius.circular(isMobile ? 16 : 20),
          border: Border.all(
            color: AppTheme.accentColor.withOpacity(0.2),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: isMobile ? 20 : 30,
              offset: Offset(0, isMobile ? 10 : 15),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(isMobile ? 12 : 16),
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
              child: Icon(
                Icons.delete_forever,
                color: Colors.white,
                size: isMobile ? 24 : 32,
              ),
            ),
            
            SizedBox(height: isMobile ? 16 : 20),
            
            Text(
              'Delete Node?',
              style: isMobile 
                ? AppTheme.heading3.copyWith(fontWeight: FontWeight.w800)
                : AppTheme.heading2.copyWith(fontWeight: FontWeight.w800),
            ),
            
            SizedBox(height: isMobile ? 8 : 12),
            
            Text(
              'Are you sure you want to delete node "${node.label}"?',
              textAlign: TextAlign.center,
              style: isMobile 
                ? AppTheme.bodySmall.copyWith(height: 1.4)
                : AppTheme.bodyMedium.copyWith(height: 1.5),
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
                  style: isMobile 
                    ? AppTheme.bodySmall.copyWith(color: AppTheme.accentColor, fontWeight: FontWeight.w600)
                    : AppTheme.bodySmall.copyWith(color: AppTheme.accentColor, fontWeight: FontWeight.w600),
                ),
              ),
            ],
            
            SizedBox(height: isMobile ? 20 : 24),
            
            Flex(
              direction: isMobile ? Axis.vertical : Axis.horizontal,
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: isMobile ? 12 : 16),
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
                
                SizedBox(width: isMobile ? 0 : 12, height: isMobile ? 12 : 0),
                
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
                      padding: EdgeInsets.symmetric(vertical: isMobile ? 12 : 16),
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

// Responsive Grid Painter
class ResponsiveGridPainter extends CustomPainter {
  final double scale;
  final double opacity;
  final bool isMobile;
  final bool isTablet;

  ResponsiveGridPainter({
    required this.scale,
    required this.opacity,
    required this.isMobile,
    required this.isTablet,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final baseSpacing = isMobile ? 30.0 : (isTablet ? 35.0 : 40.0);
    final adjustedSpacing = baseSpacing * math.max(0.5, math.min(2.0, scale));
    final gridOpacity = (0.15 * opacity * (1.0 / math.max(1.0, scale * 0.8))).clamp(0.02, 0.15);
    
    final mainGridPaint = Paint()
      ..color = AppTheme.primaryColor.withOpacity(gridOpacity)
      ..strokeWidth = isMobile ? 0.8 : 1.0;
    
    final secondaryGridPaint = Paint()
      ..color = AppTheme.secondaryColor.withOpacity(gridOpacity * 0.5)
      ..strokeWidth = isMobile ? 0.4 : 0.5;
    
    final fineSpacing = adjustedSpacing / (isMobile ? 3 : 4);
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
    
    if (!isMobile) {
      final highlightPaint = Paint()
        ..color = AppTheme.primaryColor.withOpacity(0.03 * opacity)
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(
        Offset(size.width * 0.1, size.height * 0.1),
        (isTablet ? 25 : 30) * scale,
        highlightPaint,
      );
      canvas.drawCircle(
        Offset(size.width * 0.9, size.height * 0.9),
        (isTablet ? 30 : 40) * scale,
        highlightPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant ResponsiveGridPainter oldDelegate) {
    return oldDelegate.scale != scale || 
           oldDelegate.opacity != opacity || 
           oldDelegate.isMobile != isMobile ||
           oldDelegate.isTablet != isTablet;
  }
}

// Responsive Tree Connection Painter
class ResponsiveTreeConnectionPainter extends CustomPainter {
  final TreeNode root;
  final TreeNode? activeNode;
  final double scale;
  final bool isMobile;

  ResponsiveTreeConnectionPainter(this.root, this.activeNode, this.scale, this.isMobile);

  @override
  void paint(Canvas canvas, Size size) {
    _drawResponsiveConnections(canvas, root);
  }

  void _drawResponsiveConnections(Canvas canvas, TreeNode parentNode) {
    for (TreeNode child in parentNode.children) {
      if (child.parent?.id == parentNode.id) {
        _drawResponsiveBezierConnection(canvas, parentNode, child);
      }
      _drawResponsiveConnections(canvas, child);
    }
  }

  void _drawResponsiveBezierConnection(Canvas canvas, TreeNode parent, TreeNode child) {
    final startPoint = Offset(parent.x, parent.y + (isMobile ? 35 : 40));
    final endPoint = Offset(child.x, child.y - (isMobile ? 35 : 40));
    
    final isActive = parent.id == activeNode?.id || child.id == activeNode?.id;
    final distance = (endPoint - startPoint).distance;
    
    final midX = (startPoint.dx + endPoint.dx) / 2;
    final midY = (startPoint.dy + endPoint.dy) / 2;
    
    final curveIntensity = (distance * (isMobile ? 0.25 : 0.3)).clamp(
      isMobile ? 15.0 : 20.0, 
      isMobile ? 60.0 : 80.0
    );
    final controlPoint = Offset(midX, midY - curveIntensity);
    
    final gradientColors = isActive 
      ? [
          AppTheme.primaryColor,
          AppTheme.primaryColor.withOpacity(0.8),
          AppTheme.secondaryColor.withOpacity(0.9),
        ]
      : [
          AppTheme.primaryColor.withOpacity(0.8),
          AppTheme.primaryColor.withOpacity(0.6),
          AppTheme.primaryColor.withOpacity(0.4),
        ];
    
    final strokeWidth = isActive 
      ? (isMobile ? 2.5 : 3.5) 
      : (isMobile ? 1.8 : 2.5);
    
    final paint = Paint()
      ..shader = LinearGradient(
        colors: gradientColors,
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromPoints(startPoint, endPoint))
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    
    final glowPaint = Paint()
      ..color = isActive 
        ? AppTheme.primaryColor.withOpacity(isMobile ? 0.1 : 0.15)
        : AppTheme.primaryColor.withOpacity(isMobile ? 0.05 : 0.08)
      ..strokeWidth = strokeWidth + (isMobile ? 4 : 6)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, isMobile ? 3 : 4);
    
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(isMobile ? 0.04 : 0.06)
      ..strokeWidth = strokeWidth + 1
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    final path = Path()
      ..moveTo(startPoint.dx, startPoint.dy)
      ..quadraticBezierTo(
        controlPoint.dx, 
        controlPoint.dy,
        endPoint.dx, 
        endPoint.dy,
      );
    
    final shadowPath = Path()
      ..moveTo(startPoint.dx + 1, startPoint.dy + 1)
      ..quadraticBezierTo(
        controlPoint.dx + 1, 
        controlPoint.dy + 1,
        endPoint.dx + 1, 
        endPoint.dy + 1,
      );
    
    canvas.drawPath(path, glowPaint);
    canvas.drawPath(shadowPath, shadowPaint);
    canvas.drawPath(path, paint);
    
    _drawResponsiveConnectionPoints(canvas, startPoint, endPoint, isActive);
  }

  void _drawResponsiveConnectionPoints(Canvas canvas, Offset start, Offset end, bool isActive) {
    final glowPaint = Paint()
      ..color = isActive 
        ? AppTheme.primaryColor.withOpacity(isMobile ? 0.2 : 0.3)
        : AppTheme.primaryColor.withOpacity(isMobile ? 0.15 : 0.2)
      ..style = PaintingStyle.fill
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, isMobile ? 2 : 3);
    
    final pointPaint = Paint()
      ..shader = RadialGradient(
        colors: isActive 
          ? [AppTheme.primaryColor, AppTheme.primaryColor.withOpacity(0.8)]
          : [AppTheme.primaryColor, AppTheme.primaryColor.withOpacity(0.7)],
        stops: const [0.0, 1.0],
      ).createShader(Rect.fromCircle(center: start, radius: 4))
      ..style = PaintingStyle.fill;
    
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(isMobile ? 0.1 : 0.15)
      ..style = PaintingStyle.fill;
    
    final radius = isActive 
      ? (isMobile ? 2.8 : 3.5) 
      : (isMobile ? 2.2 : 2.8);
    final glowRadius = radius + (isMobile ? 1.5 : 2);
    
    canvas.drawCircle(Offset(start.dx + 0.5, start.dy + 0.5), radius, shadowPaint);
    canvas.drawCircle(start, glowRadius, glowPaint);
    canvas.drawCircle(start, radius, pointPaint);
    
    canvas.drawCircle(Offset(end.dx + 0.5, end.dy + 0.5), radius, shadowPaint);
    canvas.drawCircle(end, glowRadius, glowPaint);
    canvas.drawCircle(end, radius, pointPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}