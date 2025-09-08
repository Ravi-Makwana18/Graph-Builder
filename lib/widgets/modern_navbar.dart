import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher.dart' as url_launcher;
import '../utils/app_theme.dart';

class ModernNavbar extends StatefulWidget {
  final ScrollController scrollController;
  
  const ModernNavbar({
    super.key,
    required this.scrollController,
  });

  @override
  State<ModernNavbar> createState() => _ModernNavbarState();
}

class _ModernNavbarState extends State<ModernNavbar> {
  bool _isScrolled = false;
  
  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_onScroll);
  }
  
  @override
  void dispose() {
    widget.scrollController.removeListener(_onScroll);
    super.dispose();
  }
  
  void _onScroll() {
    final isScrolled = widget.scrollController.offset > 20;
    if (_isScrolled != isScrolled) {
      setState(() {
        _isScrolled = isScrolled;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmall = screenWidth < 320;
    final isSmall = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1024;
    final isDesktop = screenWidth >= 1024;
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      height: isVerySmall ? 60 : (isSmall ? 65 : (isTablet ? 70 : 75)),
      decoration: BoxDecoration(
        color: _isScrolled 
          ? Colors.white.withOpacity(0.95)
          : Colors.white,
        boxShadow: _isScrolled
          ? [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 2),
              ),
            ]
          : [],
        border: Border(
          bottom: BorderSide(
            color: AppTheme.primaryColor.withOpacity(_isScrolled ? 0.1 : 0.05),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        child: Container(
          constraints: BoxConstraints(
            maxWidth: isDesktop ? 1200 : double.infinity,
          ),
          margin: EdgeInsets.symmetric(
            horizontal: isVerySmall ? 8 : (isSmall ? 12 : (isTablet ? 16 : 24)),
          ),
          child: isSmall ? _buildMobileNavbar() : _buildDesktopNavbar(),
        ),
      ),
    );
  }

  Widget _buildMobileNavbar() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmall = screenWidth < 320;
    
    return Row(
      children: [
        // Logo Section
        Expanded(
          child: _buildLogo(isVerySmall),
        ),
        
        // GitHub Button (Mobile)
        _buildGitHubButton(true, isVerySmall),
        
        const SizedBox(width: 8),
        
        // Menu Button
        _buildMenuButton(isVerySmall),
      ],
    );
  }

  Widget _buildDesktopNavbar() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth >= 600 && screenWidth < 1024;
    
    return Row(
      children: [
        // Logo Section
        _buildLogo(false),
        
        const Spacer(),
        
        // Navigation Items
        if (!isTablet) ...[
          _buildNavItem('Features', () => _scrollToSection(1)),
          const SizedBox(width: 24),
          _buildNavItem('About', () => _scrollToSection(2)),
          const SizedBox(width: 24),
          _buildNavItem('Tech Stack', () => _scrollToSection(3)),
          const SizedBox(width: 32),
        ],
        
        // GitHub Button (Desktop)
        _buildGitHubButton(false, false),
      ],
    );
  }

  Widget _buildLogo(bool isVerySmall) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.all(isVerySmall ? 6 : 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.primaryColor,
                AppTheme.secondaryColor,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(isVerySmall ? 8 : 10),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryColor.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            Icons.account_tree,
            color: Colors.white,
            size: isVerySmall ? 16 : 20,
          ),
        ),
        
        const SizedBox(width: 8),
        
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Graph Builder',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: isVerySmall ? 14 : 18,
                  color: AppTheme.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              if (!isVerySmall)
                Text(
                  'Dynamic Tree Visualizer',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNavItem(String title, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildGitHubButton(bool isMobile, bool isVerySmall) {
    return Material(
      elevation: 4,
      borderRadius: BorderRadius.circular(isVerySmall ? 8 : (isMobile ? 10 : 12)),
      shadowColor: AppTheme.textPrimary.withOpacity(0.2),
      child: InkWell(
        onTap: _openGitHubRepository,
        borderRadius: BorderRadius.circular(isVerySmall ? 8 : (isMobile ? 10 : 12)),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: isVerySmall ? 8 : (isMobile ? 10 : 12),
            vertical: isVerySmall ? 6 : (isMobile ? 8 : 10),
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.textPrimary,
                AppTheme.textPrimary.withOpacity(0.8),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(isVerySmall ? 8 : (isMobile ? 10 : 12)),
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.code,
                color: Colors.white,
                size: isVerySmall ? 12 : (isMobile ? 14 : 16),
              ),
              
              if (!isVerySmall) ...[
                const SizedBox(width: 6),
                Text(
                  isMobile ? 'Code' : 'GitHub Code',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: isMobile ? 12 : 14,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuButton(bool isVerySmall) {
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(isVerySmall ? 6 : 8),
      child: InkWell(
        onTap: _showMobileMenu,
        borderRadius: BorderRadius.circular(isVerySmall ? 6 : 8),
        child: Container(
          padding: EdgeInsets.all(isVerySmall ? 6 : 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(isVerySmall ? 6 : 8),
            border: Border.all(
              color: AppTheme.primaryColor.withOpacity(0.2),
            ),
          ),
          child: Icon(
            Icons.menu,
            color: AppTheme.primaryColor,
            size: isVerySmall ? 16 : 20,
          ),
        ),
      ),
    );
  }

  // Open GitHub Repository - Direct link to Graph-Builder
  void _openGitHubRepository() async {
    const url = 'https://github.com/Ravi-Makwana18/Graph-Builder';
    
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
      } else {
        if (mounted) {
          _showErrorSnackBar('Could not open GitHub repository');
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Error opening GitHub: ${e.toString()}');
      }
    }
  }

  void _showMobileMenu() {
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(top: 12, bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              
              // Menu items
              _buildMobileMenuItem('🎮 Features', () => _scrollToSection(1)),
              _buildMobileMenuItem('👨‍💻 About Developer', () => _scrollToSection(2)),
              _buildMobileMenuItem('🛠️ Tech Stack', () => _scrollToSection(3)),
              
              const SizedBox(height: 12),
              
              // GitHub Link
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 20),
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _openGitHubRepository();
                  },
                  icon: const Icon(Icons.code, size: 18),
                  label: const Text('View on GitHub'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.textPrimary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMobileMenuItem(String title, VoidCallback onTap) {
    return ListTile(
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppTheme.textPrimary,
        ),
      ),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    );
  }

  void _scrollToSection(int section) {
    // Calculate scroll positions based on your layout
    double targetOffset = 0;
    
    switch (section) {
      case 1: // Features
        targetOffset = MediaQuery.of(context).size.height * 1.2;
        break;
      case 2: // About
        targetOffset = MediaQuery.of(context).size.height * 2.0;
        break;
      case 3: // Tech Stack
        targetOffset = MediaQuery.of(context).size.height * 2.5;
        break;
    }
    
    widget.scrollController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeInOutCubic,
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.error_outline,
              color: Colors.white,
              size: 16,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.errorColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 3),
      ),
    );
  }
  
  Future<bool> canLaunchUrl(Uri uri) async {
    return await url_launcher.canLaunchUrl(uri);
  }
}