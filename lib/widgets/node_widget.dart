import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/tree_node.dart';
import '../utils/app_theme.dart';

class EnhancedNodeWidget extends StatefulWidget {
  final TreeNode node;
  final bool isActive;
  final double scale;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const EnhancedNodeWidget({
    super.key,
    required this.node,
    required this.isActive,
    required this.scale,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  State<EnhancedNodeWidget> createState() => _EnhancedNodeWidgetState();
}

class _EnhancedNodeWidgetState extends State<EnhancedNodeWidget>
    with TickerProviderStateMixin {
  late AnimationController _hoverController;
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;
  late Animation<double> _pulseAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    
    _hoverController = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.08,
    ).animate(CurvedAnimation(
      parent: _hoverController,
      curve: Curves.elasticOut,
    ));

    _glowAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _hoverController,
      curve: Curves.easeInOut,
    ));
    
    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    
    if (widget.isActive) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(EnhancedNodeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.isActive && oldWidget.isActive) {
      _pulseController.stop();
      _pulseController.reset();
    }
  }

  @override
  void dispose() {
    _hoverController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const size = 80.0;
    final adjustedSize = size * (0.8 + 0.2 * widget.scale).clamp(0.6, 1.2);
    
    return Positioned(
      left: widget.node.x - adjustedSize / 2,
      top: widget.node.y - adjustedSize / 2,
      child: MouseRegion(
        onEnter: (_) {
          setState(() => _isHovered = true);
          _hoverController.forward();
        },
        onExit: (_) {
          setState(() => _isHovered = false);
          _hoverController.reverse();
        },
        child: GestureDetector(
          onTap: widget.onTap,
          onLongPress: widget.onLongPress,
          child: AnimatedBuilder(
            animation: Listenable.merge([_hoverController, _pulseController]),
            builder: (context, child) {
              final currentScale = _scaleAnimation.value;
              final pulseScale = widget.isActive ? _pulseAnimation.value : 1.0;
              final combinedScale = currentScale * pulseScale;
              
              return Transform.scale(
                scale: combinedScale,
                child: Container(
                  width: adjustedSize,
                  height: adjustedSize,
                  decoration: BoxDecoration(
                    gradient: widget.isActive
                        ? const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppTheme.primaryColor,
                              AppTheme.secondaryColor,
                            ],
                            stops: [0.0, 1.0],
                          )
                        : const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white,
                              Color(0xFFF8FAFC),
                            ],
                          ),
                    borderRadius: BorderRadius.circular(adjustedSize / 2),
                    border: Border.all(
                      color: widget.isActive
                          ? Colors.white.withOpacity(0.9)
                          : AppTheme.primaryColor.withOpacity(_isHovered ? 0.6 : 0.3),
                      width: widget.isActive ? 3.0 : 2.5,
                    ),
                    boxShadow: [
                      // Main shadow
                      BoxShadow(
                        color: widget.isActive
                            ? AppTheme.primaryColor.withOpacity(0.4)
                            : Colors.black.withOpacity(0.15),
                        blurRadius: widget.isActive ? 20.0 : 12.0,
                        offset: Offset(0, widget.isActive ? 8 : 6),
                        spreadRadius: widget.isActive ? 2 : 0,
                      ),
                      // Glow effect
                      if (_isHovered || widget.isActive)
                        BoxShadow(
                          color: AppTheme.primaryColor.withOpacity(
                            0.3 * (_glowAnimation.value + (widget.isActive ? 0.5 : 0))
                          ),
                          blurRadius: 25.0,
                          offset: const Offset(0, 0),
                          spreadRadius: 3,
                        ),
                      // Inner highlight
                      BoxShadow(
                        color: Colors.white.withOpacity(
                          widget.isActive ? 0.3 : 0.8
                        ),
                        blurRadius: 8.0,
                        offset: const Offset(-2, -2),
                        spreadRadius: -4,
                      ),
                    ],
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(adjustedSize / 2),
                      gradient: widget.isActive
                          ? null
                          : RadialGradient(
                              center: Alignment.topLeft,
                              radius: 1.2,
                              colors: [
                                Colors.white.withOpacity(0.8),
                                Colors.transparent,
                              ],
                            ),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Main label
                          Text(
                            widget.node.label,
                            style: GoogleFonts.montserrat(
                              fontSize: (16 * (0.8 + 0.2 * widget.scale)).clamp(12, 20),
                              fontWeight: FontWeight.w800,
                              color: widget.isActive
                                  ? Colors.white
                                  : AppTheme.primaryColor,
                              shadows: widget.isActive
                                  ? [
                                      Shadow(
                                        color: Colors.black.withOpacity(0.3),
                                        offset: const Offset(1, 1),
                                        blurRadius: 2,
                                      ),
                                    ]
                                  : null,
                            ),
                          ),
                          
                          // Children count badge
                          if (widget.node.children.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                gradient: widget.isActive
                                    ? LinearGradient(
                                        colors: [
                                          Colors.white.withOpacity(0.9),
                                          Colors.white.withOpacity(0.7),
                                        ],
                                      )
                                    : LinearGradient(
                                        colors: [
                                          AppTheme.primaryColor.withOpacity(0.15),
                                          AppTheme.secondaryColor.withOpacity(0.15),
                                        ],
                                      ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: widget.isActive
                                      ? Colors.white.withOpacity(0.3)
                                      : AppTheme.primaryColor.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                '${widget.node.children.length}',
                                style: GoogleFonts.montserrat(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: widget.isActive
                                      ? AppTheme.primaryColor
                                      : AppTheme.primaryColor,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}