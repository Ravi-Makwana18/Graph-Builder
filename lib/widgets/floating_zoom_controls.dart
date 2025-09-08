import 'package:flutter/material.dart';
import 'dart:ui';
import '../utils/app_theme.dart';

class FloatingZoomControls extends StatefulWidget {
  final double currentScale;
  final double minScale;
  final double maxScale;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onZoomReset;
  final VoidCallback onFitToScreen;
  final bool isMobile;
  final bool isTablet;

  const FloatingZoomControls({
    Key? key,
    required this.currentScale,
    required this.minScale,
    required this.maxScale,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onZoomReset,
    required this.onFitToScreen,
    this.isMobile = false,
    this.isTablet = false,
  }) : super(key: key);

  @override
  State<FloatingZoomControls> createState() => _FloatingZoomControlsState();
}

class _FloatingZoomControlsState extends State<FloatingZoomControls>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  String _hoveredButton = '';

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: Duration(milliseconds: widget.isMobile ? 400 : 600),
      vsync: this,
    );
    
    _slideAnimation = Tween<Offset>(
      begin: Offset(1.2, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: widget.isMobile ? Curves.easeOut : Curves.elasticOut,
    ));
    
    _slideController.forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controlSize = widget.isMobile ? 44.0 : (widget.isTablet ? 48.0 : 56.0);
    final borderRadius = widget.isMobile ? 12.0 : 16.0;
    
    return SlideTransition(
      position: _slideAnimation,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withOpacity(0.95),
              Colors.white.withOpacity(0.9),
            ],
          ),
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(
            color: AppTheme.primaryColor.withOpacity(0.1),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(widget.isMobile ? 0.1 : 0.15),
              blurRadius: widget.isMobile ? 15 : 20,
              offset: Offset(0, widget.isMobile ? 8 : 10),
              spreadRadius: widget.isMobile ? 1 : 2,
            ),
            BoxShadow(
              color: AppTheme.primaryColor.withOpacity(0.1),
              blurRadius: widget.isMobile ? 20 : 30,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.isMobile ? 12 : 16, 
                    vertical: widget.isMobile ? 6 : 8
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.primaryColor.withOpacity(0.1),
                        AppTheme.secondaryColor.withOpacity(0.1),
                      ],
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.zoom_in,
                        size: widget.isMobile ? 12 : 14,
                        color: AppTheme.primaryColor,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Zoom',
                        style: TextStyle(
                          fontSize: widget.isMobile ? 10 : 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryColor,
                          fontFamily: AppTheme.primaryFontFamily,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Zoom In
                _buildZoomButton(
                  icon: Icons.add,
                  onPressed: widget.currentScale < widget.maxScale ? widget.onZoomIn : null,
                  tooltip: 'Zoom In',
                  buttonKey: 'zoomIn',
                  size: controlSize,
                ),
                
                _buildDivider(),
                
                // Zoom Out
                _buildZoomButton(
                  icon: Icons.remove,
                  onPressed: widget.currentScale > widget.minScale ? widget.onZoomOut : null,
                  tooltip: 'Zoom Out',
                  buttonKey: 'zoomOut',
                  size: controlSize,
                ),
                
                _buildDivider(),
                
                // Fit to Screen
                _buildZoomButton(
                  icon: Icons.fit_screen,
                  onPressed: widget.onFitToScreen,
                  tooltip: 'Fit to Screen',
                  buttonKey: 'fitScreen',
                  size: controlSize,
                ),
                
                _buildDivider(),
                
                // Reset Zoom
                _buildZoomButton(
                  icon: Icons.refresh,
                  onPressed: widget.onZoomReset,
                  tooltip: 'Reset Zoom',
                  buttonKey: 'reset',
                  isLast: true,
                  size: controlSize,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildZoomButton({
    required IconData icon,
    required VoidCallback? onPressed,
    required String tooltip,
    required String buttonKey,
    required double size,
    bool isLast = false,
  }) {
    final isHovered = _hoveredButton == buttonKey;
    final isEnabled = onPressed != null;
    
    return MouseRegion(
      onEnter: widget.isMobile ? null : (_) => setState(() => _hoveredButton = buttonKey),
      onExit: widget.isMobile ? null : (_) => setState(() => _hoveredButton = ''),
      child: Tooltip(
        message: tooltip,
        textStyle: TextStyle(
          fontFamily: AppTheme.primaryFontFamily,
          fontSize: widget.isMobile ? 10 : 12,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.8),
          borderRadius: BorderRadius.circular(8),
        ),
        child: AnimatedContainer(
          duration: Duration(milliseconds: 200),
          width: size,
          height: size - 8,
          decoration: BoxDecoration(
            color: isHovered && isEnabled && !widget.isMobile
              ? AppTheme.primaryColor.withOpacity(0.1)
              : Colors.transparent,
            borderRadius: BorderRadius.vertical(
              bottom: isLast ? Radius.circular(widget.isMobile ? 8 : 12) : Radius.zero,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onPressed,
              borderRadius: BorderRadius.vertical(
                bottom: isLast ? Radius.circular(widget.isMobile ? 8 : 12) : Radius.zero,
              ),
              child: Container(
                child: Icon(
                  icon,
                  color: isEnabled
                    ? (isHovered && !widget.isMobile ? AppTheme.primaryColor : AppTheme.textSecondary)
                    : Colors.grey.shade400,
                  size: widget.isMobile ? 18 : 20,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 1,
      margin: EdgeInsets.symmetric(horizontal: widget.isMobile ? 6 : 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            AppTheme.primaryColor.withOpacity(0.2),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}