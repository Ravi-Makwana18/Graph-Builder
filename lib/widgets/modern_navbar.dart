import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class ModernNavbar extends StatefulWidget {
  final ScrollController scrollController;

  const ModernNavbar({Key? key, required this.scrollController}) : super(key: key);

  @override
  State<ModernNavbar> createState() => _ModernNavbarState();
}

class _ModernNavbarState extends State<ModernNavbar>
    with TickerProviderStateMixin {
  String _hoveredItem = '';
  bool _isScrolled = false;
  late AnimationController _underlineController;
  late Animation<double> _underlineAnimation;

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_onScroll);
    
    _underlineController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    _underlineAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _underlineController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_onScroll);
    _underlineController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final isScrolled = widget.scrollController.offset > 50;
    if (_isScrolled != isScrolled) {
      setState(() {
        _isScrolled = isScrolled;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = MediaQuery.of(context).size.width;
        final isMobile = screenWidth < 600;
        final isTablet = screenWidth >= 600 && screenWidth < 1024;
        
        return SafeArea(
          child: AnimatedContainer(
            duration: Duration(milliseconds: 200),
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 16 : 24, 
              vertical: isMobile ? 12 : 16
            ),
            decoration: BoxDecoration(
              color: _isScrolled 
                ? Colors.white.withOpacity(0.95)
                : AppTheme.navbarBackground,
              border: _isScrolled 
                ? Border(bottom: BorderSide(color: AppTheme.primaryColor.withOpacity(0.1), width: 1))
                : null,
              boxShadow: _isScrolled ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 20,
                  offset: Offset(0, 4),
                ),
              ] : [
                BoxShadow(
                  color: AppTheme.navbarShadow,
                  blurRadius: 10,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: isMobile 
              ? _buildMobileNavbar()
              : _buildDesktopNavbar(isTablet),
          ),
        );
      },
    );
  }

  Widget _buildMobileNavbar() {
    return Row(
      children: [
        // Compact Brand Section
        Expanded(
          child: Row(
            children: [
              // Logo
              Container(
                padding: EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.account_tree,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              SizedBox(width: 8),
              // Compact Title
              Flexible(
                child: Text(
                  'Tree Visualizer',
                  style: AppTheme.headingSmall.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        
        // Mobile Menu Button
        _buildMobileMenuButton(),
      ],
    );
  }

  Widget _buildDesktopNavbar(bool isTablet) {
    return Row(
      children: [
        // Enhanced Logo and Brand
        _buildBrandSection(isTablet),
        
        Spacer(),
        
        // Enhanced Navigation Links
        if (!isTablet) ...[
          Row(
            children: [
              _buildNavLink(
                'Features', 
                Icons.auto_awesome,
                () => _scrollToSection(1300),
                isTablet,
              ),
              SizedBox(width: 32),
              _buildNavLink(
                'Demo', 
                Icons.play_circle_outline,
                () => _scrollToSection(650),
                isTablet,
              ),
              SizedBox(width: 32),
              _buildNavLink(
                'About', 
                Icons.info_outline,
                () => _scrollToSection(2200),
                isTablet,
              ),
              SizedBox(width: 40),
              
              // Enhanced GitHub Button
              _buildGitHubButton(isTablet),
            ],
          ),
        ] else ...[
          // Tablet: Simplified navigation
          Row(
            children: [
              _buildNavLink(
                'Demo', 
                Icons.play_circle_outline,
                () => _scrollToSection(650),
                isTablet,
              ),
              SizedBox(width: 24),
              _buildGitHubButton(isTablet),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildBrandSection(bool isTablet) {
    return Flexible(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Animated Logo Container
          AnimatedContainer(
            duration: Duration(milliseconds: 300),
            padding: EdgeInsets.all(_isScrolled ? 6 : 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryColor,
                  AppTheme.secondaryColor,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(_isScrolled ? 10 : 12),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withOpacity(0.3),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              Icons.account_tree,
              color: Colors.white,
              size: _isScrolled ? 20 : 24,
            ),
          ),
          
          SizedBox(width: 12),
          
          // Brand Text with Animation
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Dynamic Tree Visualizer',
                  style: AppTheme.headingMedium.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.02,
                    fontSize: _isScrolled ? 18 : 20,
                    color: AppTheme.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                if (!_isScrolled && !isTablet) ...[
                  SizedBox(height: 2),
                  Text(
                    'Interactive Data Structure Builder',
                    style: AppTheme.labelMedium.copyWith(
                      color: AppTheme.textLight,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.02,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileMenuButton() {
    return IconButton(
      onPressed: () => _showMobileMenu(),
      icon: Icon(
        Icons.menu,
        color: AppTheme.primaryColor,
        size: 24,
      ),
      style: IconButton.styleFrom(
        backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  void _showMobileMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            
            SizedBox(height: 24),
            
            // Menu items
            _buildMobileMenuItem('Features', Icons.auto_awesome, () => _scrollToSection(1300)),
            _buildMobileMenuItem('Demo', Icons.play_circle_outline, () => _scrollToSection(650)),
            _buildMobileMenuItem('About', Icons.info_outline, () => _scrollToSection(2200)),
            
            SizedBox(height: 16),
            
            // GitHub button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _openGitHub();
                },
                icon: Icon(Icons.code),
                label: Text('View on GitHub'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            
            SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileMenuItem(String title, IconData icon, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryColor),
      title: Text(
        title,
        style: AppTheme.bodyLarge.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  Widget _buildNavLink(String text, IconData icon, VoidCallback onTap, bool isTablet) {
    final isHovered = _hoveredItem == text;
    
    return MouseRegion(
      onEnter: (_) {
        setState(() => _hoveredItem = text);
        _underlineController.forward();
      },
      onExit: (_) {
        setState(() => _hoveredItem = '');
        _underlineController.reverse();
      },
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Navigation content with icon and text
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: Duration(milliseconds: 200),
                    child: Icon(
                      icon,
                      size: 16,
                      color: isHovered 
                        ? AppTheme.primaryColor 
                        : AppTheme.textSecondary,
                    ),
                  ),
                  SizedBox(width: 6),
                  AnimatedDefaultTextStyle(
                    duration: Duration(milliseconds: 200),
                    style: AppTheme.labelLarge.copyWith(
                      color: isHovered 
                        ? AppTheme.primaryColor 
                        : AppTheme.textSecondary,
                      fontWeight: isHovered ? FontWeight.w600 : FontWeight.w500,
                      letterSpacing: 0.02,
                      fontSize: isTablet ? 13 : 14,
                    ),
                    child: Text(text),
                  ),
                ],
              ),
              
              SizedBox(height: 4),
              
              // Animated underline
              AnimatedBuilder(
                animation: _underlineAnimation,
                builder: (context, child) {
                  return Container(
                    height: 2,
                    width: isHovered ? 60 * _underlineAnimation.value : 0,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.primaryColor,
                          AppTheme.secondaryColor,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(1),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGitHubButton(bool isTablet) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hoveredItem = 'github'),
      onExit: (_) => setState(() => _hoveredItem = ''),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        transform: Matrix4.identity()
          ..scale(_hoveredItem == 'github' ? 1.05 : 1.0),
        child: ElevatedButton.icon(
          onPressed: () => _openGitHub(),
          icon: Icon(
            Icons.code,
            size: isTablet ? 16 : 18,
          ),
          label: Text(
            'GitHub',
            style: TextStyle(fontSize: isTablet ? 13 : 14),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: _hoveredItem == 'github'
              ? AppTheme.textPrimary
              : AppTheme.primaryColor,
            foregroundColor: Colors.white,
            elevation: _hoveredItem == 'github' ? 12 : 4,
            shadowColor: AppTheme.primaryColor.withOpacity(0.4),
            padding: EdgeInsets.symmetric(
              horizontal: isTablet ? 16 : 20, 
              vertical: isTablet ? 10 : 12
            ),
            textStyle: AppTheme.buttonStyle.copyWith(
              fontWeight: FontWeight.w600,
              letterSpacing: 0.02,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
    );
  }

  void _scrollToSection(double position) {
    widget.scrollController.animateTo(
      position,
      duration: Duration(milliseconds: 1200),
      curve: Curves.easeInOutCubic,
    );
  }

  void _openGitHub() {
    showDialog(
      context: context,
      builder: (context) => _buildGitHubDialog(),
    );
  }

  Widget _buildGitHubDialog() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      elevation: 16,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: isMobile ? double.infinity : 500,
        ),
        padding: EdgeInsets.all(isMobile ? 24 : 32),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              AppTheme.primaryColor.withOpacity(0.03),
            ],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // GitHub Icon with animation
            TweenAnimationBuilder(
              duration: Duration(milliseconds: 600),
              tween: Tween<double>(begin: 0, end: 1),
              builder: (context, double value, child) {
                return Transform.scale(
                  scale: value,
                  child: Container(
                    padding: EdgeInsets.all(isMobile ? 16 : 20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppTheme.textPrimary, Colors.grey.shade800],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.textPrimary.withOpacity(0.3),
                          blurRadius: 15,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.code,
                      color: Colors.white,
                      size: isMobile ? 32 : 40,
                    ),
                  ),
                );
              },
            ),
            
            SizedBox(height: 24),
            
            Text(
              'View Source Code',
              style: isMobile 
                ? AppTheme.headingMedium.copyWith(fontWeight: FontWeight.w800)
                : AppTheme.headingLarge.copyWith(fontWeight: FontWeight.w800),
            ),
            
            SizedBox(height: 12),
            
            Text(
              'Explore the complete source code for this Dynamic Tree Visualizer and other amazing projects by Ravi Makwana.',
              textAlign: TextAlign.center,
              style: isMobile 
                ? AppTheme.bodyMedium.copyWith(height: 1.6, color: AppTheme.textSecondary)
                : AppTheme.bodyLarge.copyWith(height: 1.6, color: AppTheme.textSecondary),
            ),
            
            SizedBox(height: 24),
            
            // GitHub Profile Link with enhanced styling
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryColor.withOpacity(0.1),
                    AppTheme.secondaryColor.withOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.primaryColor.withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.person,
                    color: AppTheme.primaryColor,
                    size: 20,
                  ),
                  SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      'github.com/Ravi-Makwana18',
                      style: AppTheme.codeStyle.copyWith(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.w700,
                        fontSize: isMobile ? 12 : 14,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            
            SizedBox(height: 24),
            
            // Featured Projects
            Text(
              'Featured Projects',
              style: AppTheme.headingSmall.copyWith(
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            
            SizedBox(height: 12),
            
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                _buildProjectChip('🎮 Typing Blitz Arena'),
                _buildProjectChip('🎓 Digital School Platform'),
                _buildProjectChip('🧠 Memory Craft'),
              ],
            ),
            
            SizedBox(height: 32),
            
            // Action Buttons
            if (isMobile) ...[
              // Mobile: Stack vertically
              Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(Icons.open_in_new, size: 18),
                      label: Text('Visit GitHub'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.textPrimary,
                        foregroundColor: Colors.white,
                        elevation: 8,
                        shadowColor: AppTheme.textPrimary.withOpacity(0.4),
                        padding: EdgeInsets.symmetric(vertical: 16),
                        textStyle: AppTheme.buttonStyle.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text('Close'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppTheme.textSecondary,
                        padding: EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ] else ...[
              // Desktop: Horizontal
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    child: Text(
                      'Close',
                      style: AppTheme.buttonStyle.copyWith(
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.open_in_new, size: 18),
                    label: Text('Visit GitHub'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.textPrimary,
                      foregroundColor: Colors.white,
                      elevation: 8,
                      shadowColor: AppTheme.textPrimary.withOpacity(0.4),
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      textStyle: AppTheme.buttonStyle.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProjectChip(String projectName) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.secondaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.secondaryColor.withOpacity(0.3),
        ),
      ),
      child: Text(
        projectName,
        style: AppTheme.bodySmall.copyWith(
          color: AppTheme.secondaryColor,
          fontWeight: FontWeight.w600,
          fontSize: 11,
        ),
      ),
    );
  }
}