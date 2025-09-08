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

  const FloatingZoomControls({
    super.key,
    required this.currentScale,
    required this.minScale,
    required this.maxScale,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onZoomReset,
    required this.onFitToScreen,
  });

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
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(1.2, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.elasticOut,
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
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppTheme.primaryColor.withOpacity(0.1),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 20,
              offset: const Offset(0, 10),
              spreadRadius: 2,
            ),
            BoxShadow(
              color: AppTheme.primaryColor.withOpacity(0.1),
              blurRadius: 30,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.primaryColor.withOpacity(0.1),
                        AppTheme.secondaryColor.withOpacity(0.1),
                      ],
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.zoom_in,
                        size: 14,
                        color: AppTheme.primaryColor,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Zoom',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryColor,
                          fontFamily: 'Inter',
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
                ),
                
                _buildDivider(),
                
                // Zoom Out
                _buildZoomButton(
                  icon: Icons.remove,
                  onPressed: widget.currentScale > widget.minScale ? widget.onZoomOut : null,
                  tooltip: 'Zoom Out',
                  buttonKey: 'zoomOut',
                ),
                
                _buildDivider(),
                
                // Fit to Screen
                _buildZoomButton(
                  icon: Icons.fit_screen,
                  onPressed: widget.onFitToScreen,
                  tooltip: 'Fit to Screen',
                  buttonKey: 'fitScreen',
                ),
                
                _buildDivider(),
                
                // Reset Zoom
                _buildZoomButton(
                  icon: Icons.refresh,
                  onPressed: widget.onZoomReset,
                  tooltip: 'Reset Zoom',
                  buttonKey: 'reset',
                  isLast: true,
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
    bool isLast = false,
  }) {
    final isHovered = _hoveredButton == buttonKey;
    final isEnabled = onPressed != null;
    
    return MouseRegion(
      onEnter: (_) => setState(() => _hoveredButton = buttonKey),
      onExit: (_) => setState(() => _hoveredButton = ''),
      child: Tooltip(
        message: tooltip,
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.8),
          borderRadius: BorderRadius.circular(8),
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 56,
          height: 48,
          decoration: BoxDecoration(
            color: isHovered && isEnabled
              ? AppTheme.primaryColor.withOpacity(0.1)
              : Colors.transparent,
            borderRadius: BorderRadius.vertical(
              bottom: isLast ? const Radius.circular(12) : Radius.zero,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onPressed,
              borderRadius: BorderRadius.vertical(
                bottom: isLast ? const Radius.circular(12) : Radius.zero,
              ),
              child: Container(
                child: Icon(
                  icon,
                  color: isEnabled
                    ? (isHovered ? AppTheme.primaryColor : AppTheme.textSecondary)
                    : Colors.grey.shade400,
                  size: 20,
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
      margin: const EdgeInsets.symmetric(horizontal: 8),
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