// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class HeroSection extends StatefulWidget {
  const HeroSection({super.key});

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    ));
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    
    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = MediaQuery.of(context).size;
        final isVerySmall = size.width < 480;
        final isSmall = size.width < 600;
        final isTablet = size.width < 1024;
        
        return Container(
          width: double.infinity,
          constraints: BoxConstraints(
            minHeight: _getMinHeight(size),
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFFF8FAFC),
                Colors.white,
                AppTheme.primaryColor.withOpacity(0.03),
              ],
              stops: const [0.0, 0.6, 1.0],
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: _getHorizontalPadding(size.width),
                  vertical: _getVerticalPadding(size.width),
                ),
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Logo and Title Section
                        _buildLogoSection(size),
                        
                        SizedBox(height: isVerySmall ? 20 : (isSmall ? 24 : 32)),
                        
                        // Main Heading
                        _buildMainHeading(size),
                        
                        SizedBox(height: isVerySmall ? 12 : (isSmall ? 16 : 24)),
                        
                        // Description
                        _buildDescription(size),
                        
                        SizedBox(height: isVerySmall ? 24 : (isSmall ? 32 : 48)),
                        
                        // Action Buttons
                        _buildActionButtons(size),
                        
                        // Features Preview (only on larger screens)
                        if (!isSmall) ...[
                          SizedBox(height: isTablet ? 40 : 48),
                          _buildFeaturesPreview(size),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  double _getMinHeight(Size size) {
    if (size.width < 480) return size.height * 0.7; // Very small
    if (size.width < 600) return size.height * 0.75; // Small
    if (size.width < 768) return size.height * 0.8;  // Medium
    if (size.width < 1024) return 550; // Tablet
    return 600; // Desktop
  }

  double _getHorizontalPadding(double width) {
    if (width < 480) return 12;
    if (width < 600) return 16;
    if (width < 768) return 20;
    if (width < 1024) return 32;
    return 48;
  }

  double _getVerticalPadding(double width) {
    if (width < 480) return 20;
    if (width < 600) return 30;
    if (width < 768) return 40;
    if (width < 1024) return 50;
    return 60;
  }

  Widget _buildLogoSection(Size size) {
    final isVerySmall = size.width < 480;
    final isSmall = size.width < 600;
    
    return Column(
      children: [
        // Animated Logo
        TweenAnimationBuilder(
          duration: const Duration(milliseconds: 1500),
          tween: Tween<double>(begin: 0, end: 1),
          builder: (context, double value, child) {
            return Transform.scale(
              scale: value,
              child: Container(
                padding: EdgeInsets.all(isVerySmall ? 10 : (isSmall ? 12 : 16)),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppTheme.primaryColor,
                      AppTheme.secondaryColor,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(isVerySmall ? 14 : (isSmall ? 16 : 20)),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryColor.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.account_tree,
                  color: Colors.white,
                  size: isVerySmall ? 28 : (isSmall ? 32 : (size.width < 1024 ? 40 : 48)),
                ),
              ),
            );
          },
        ),
        
        SizedBox(height: isVerySmall ? 12 : 16),
        
        // Brand Text
        Column(
          children: [
            Text(
              'Dynamic Tree Visualizer',
              textAlign: TextAlign.center,
              style: AppTheme.headingLarge.copyWith(
                fontWeight: FontWeight.w800,
                fontSize: isVerySmall ? 18 : (isSmall ? 20 : (size.width < 1024 ? 24 : 28)),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Interactive Data Structure Builder',
              textAlign: TextAlign.center,
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.textLight,
                fontWeight: FontWeight.w500,
                fontSize: isVerySmall ? 12 : (isSmall ? 13 : 14),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMainHeading(Size size) {
    final isVerySmall = size.width < 480;
    final isSmall = size.width < 600;
    
    return Container(
      constraints: BoxConstraints(
        maxWidth: size.width < 768 ? double.infinity : 800,
      ),
      padding: EdgeInsets.symmetric(horizontal: isVerySmall ? 8 : 0),
      child: Text(
        'Build & Visualize Tree Structures',
        textAlign: TextAlign.center,
        style: AppTheme.displayLarge.copyWith(
          fontSize: isVerySmall ? 26 : (isSmall ? 30 : (size.width < 768 ? 34 : (size.width < 1024 ? 40 : 48))),
          fontWeight: FontWeight.w800,
          height: 1.1,
        ),
      ),
    );
  }

  Widget _buildDescription(Size size) {
    final isVerySmall = size.width < 480;
    final isSmall = size.width < 600;
    
    return Container(
      constraints: BoxConstraints(
        maxWidth: size.width < 768 ? double.infinity : 600,
      ),
      padding: EdgeInsets.symmetric(horizontal: isVerySmall ? 12 : (isSmall ? 16 : 0)),
      child: Text(
        'Create beautiful, interactive tree data structures with real-time visualization. Perfect for learning algorithms, data structures, and building decision trees.',
        textAlign: TextAlign.center,
        style: AppTheme.bodyLarge.copyWith(
          fontSize: isVerySmall ? 13 : (isSmall ? 14 : (size.width < 1024 ? 16 : 18)),
          height: 1.6,
          color: AppTheme.textSecondary,
        ),
      ),
    );
  }

  Widget _buildActionButtons(Size size) {
    final isVerySmall = size.width < 480;
    final isSmall = size.width < 600;
    
    if (isSmall) {
      // Mobile: Stack buttons vertically
      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: isVerySmall ? 20 : 24),
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              height: isVerySmall ? 48 : 52,
              child: _buildPrimaryButton(size),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: isVerySmall ? 48 : 52,
              child: _buildSecondaryButton(size),
            ),
          ],
        ),
      );
    } else {
      // Desktop/Tablet: Horizontal layout with Wrap for safety
      return Wrap(
        alignment: WrapAlignment.center,
        spacing: 20,
        runSpacing: 12,
        children: [
          _buildPrimaryButton(size),
          _buildSecondaryButton(size),
        ],
      );
    }
  }

  Widget _buildPrimaryButton(Size size) {
    final isVerySmall = size.width < 480;
    final isSmall = size.width < 600;
    
    return ElevatedButton.icon(
      onPressed: () {
       
      },
      icon: Icon(Icons.play_arrow, size: isVerySmall ? 18 : (isSmall ? 20 : 24)),
      label: Text(
        'Try It Now',
        style: TextStyle(
          fontSize: isVerySmall ? 14 : (isSmall ? 16 : 18),
          fontWeight: FontWeight.w700,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 8,
        shadowColor: AppTheme.primaryColor.withOpacity(0.4),
        padding: EdgeInsets.symmetric(
          horizontal: isSmall ? 0 : (size.width < 1024 ? 28 : 32),
          vertical: isVerySmall ? 14 : (isSmall ? 16 : 20),
        ),
        minimumSize: isSmall ? Size.zero : const Size(180, 0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildSecondaryButton(Size size) {
    final isVerySmall = size.width < 480;
    final isSmall = size.width < 600;
    
    return OutlinedButton.icon(
      onPressed: () {
       
      },
      icon: Icon(Icons.code, size: isVerySmall ? 18 : (isSmall ? 20 : 24)),
      label: Text(
        'View Code',
        style: TextStyle(
          fontSize: isVerySmall ? 14 : (isSmall ? 16 : 18),
          fontWeight: FontWeight.w600,
        ),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppTheme.primaryColor,
        side: const BorderSide(
          color: AppTheme.primaryColor,
          width: 2,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: isSmall ? 0 : (size.width < 1024 ? 28 : 32),
          vertical: isVerySmall ? 14 : (isSmall ? 16 : 20),
        ),
        minimumSize: isSmall ? Size.zero : const Size(180, 0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildFeaturesPreview(Size size) {
    final isTablet = size.width < 1024;
    
    return Container(
      constraints: const BoxConstraints(maxWidth: 900),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: isTablet ? 2 : 4,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: isTablet ? 1.4 : 1.2,
            children: [
              _buildFeatureItem(
                Icons.touch_app,
                'Interactive',
                'Click & drag nodes, pinch, and explore',
                size,
              ),
              _buildFeatureItem(
                Icons.animation,
                'Animated',
                'Smooth animations and real-time feedback',
                size,
              ),
              _buildFeatureItem(
                Icons.palette,
                'Beautiful',
                'Modern design with professional styling',
                size,
              ),
              _buildFeatureItem(
                Icons.code,
                'Open Source',
                'Flutter powered with clean code',
                size,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String title, String description, Size size) {
    final isTablet = size.width < 1024;
    
    return Container(
      padding: EdgeInsets.all(isTablet ? 12 : 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.primaryColor.withOpacity(0.1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(isTablet ? 8 : 12),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: AppTheme.primaryColor,
              size: isTablet ? 18 : 24,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: AppTheme.labelLarge.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: isTablet ? 12 : 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            description,
            textAlign: TextAlign.center,
            style: AppTheme.bodySmall.copyWith(
              color: AppTheme.textSecondary,
              height: 1.3,
              fontSize: isTablet ? 9 : 11,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}