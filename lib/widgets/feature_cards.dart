import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class FeatureCards extends StatefulWidget {
  const FeatureCards({super.key});

  @override
  State<FeatureCards> createState() => _FeatureCardsState();
}

class _FeatureCardsState extends State<FeatureCards>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _animations;
  late List<Animation<Offset>> _slideAnimations;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      4,
      (index) => AnimationController(
        duration: Duration(milliseconds: 600 + (index * 100)),
        vsync: this,
      ),
    );

    _animations = _controllers.map((controller) {
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: controller, curve: Curves.easeOut),
      );
    }).toList();

    _slideAnimations = _controllers.map((controller) {
      return Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
        CurvedAnimation(parent: controller, curve: Curves.easeOutCubic),
      );
    }).toList();

    // Start animations with stagger
    for (int i = 0; i < _controllers.length; i++) {
      Future.delayed(Duration(milliseconds: i * 150), () {
        if (mounted) _controllers[i].forward();
      });
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = MediaQuery.of(context).size.width;
        final isMobile = screenWidth < 600;
        final isTablet = screenWidth >= 600 && screenWidth < 1024;
        
        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 16 : 24,
            vertical: isMobile ? 40 : 60,
          ),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white,
                Color(0xFFF8FAFC),
              ],
            ),
          ),
          child: Column(
            children: [
              // Section Header
              Container(
                constraints: const BoxConstraints(maxWidth: 600),
                margin: EdgeInsets.only(bottom: isMobile ? 32 : 48),
                child: Column(
                  children: [
                    Text(
                      'Powerful Features',
                      textAlign: TextAlign.center,
                      style: isMobile 
                        ? AppTheme.heading1.copyWith(
                            fontSize: 28, 
                            fontWeight: FontWeight.w800
                          )
                        : AppTheme.heading1.copyWith(
                            fontSize: isTablet ? 36 : 40, 
                            fontWeight: FontWeight.w800
                          ),
                    ),
                    SizedBox(height: isMobile ? 12 : 16),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: isMobile ? 8 : 0),
                      child: Text(
                        'Everything you need to build and visualize beautiful tree structures',
                        textAlign: TextAlign.center,
                        style: isMobile 
                          ? AppTheme.bodyMedium.copyWith(
                              color: AppTheme.textSecondary,
                              fontSize: 14,
                            )
                          : AppTheme.bodyLarge.copyWith(
                              color: AppTheme.textSecondary
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Feature Cards Grid
              Container(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: LayoutBuilder(
                  builder: (context, localConstraints) {
                    return GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: isMobile ? 1 : (isTablet ? 2 : 4),
                      crossAxisSpacing: isMobile ? 0 : 20,
                      mainAxisSpacing: isMobile ? 16 : 20,
                      childAspectRatio: isMobile ? 3.5 : (isTablet ? 1.3 : 1.0),
                      children: [
                        _buildFeatureCard(
                          0,
                          Icons.touch_app,
                          'Interactive Controls',
                          'Click, drag, zoom, and pan to explore your tree structures with intuitive gestures.',
                          AppTheme.primaryColor,
                          isMobile,
                        ),
                        _buildFeatureCard(
                          1,
                          Icons.animation,
                          'Smooth Animations',
                          'Beautiful transitions and real-time visual feedback for every interaction.',
                          AppTheme.secondaryColor,
                          isMobile,
                        ),
                        _buildFeatureCard(
                          2,
                          Icons.palette,
                          'Modern Design',
                          'Clean, professional interface with carefully crafted visual elements.',
                          AppTheme.accentColor,
                          isMobile,
                        ),
                        _buildFeatureCard(
                          3,
                          Icons.code,
                          'Open Source',
                          'Built with Flutter and Dart. Clean, readable code available on GitHub.',
                          AppTheme.successColor,
                          isMobile,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFeatureCard(
    int index,
    IconData icon,
    String title,
    String description,
    Color color,
    bool isMobile,
  ) {
    return FadeTransition(
      opacity: _animations[index],
      child: SlideTransition(
        position: _slideAnimations[index],
        child: Container(
          padding: EdgeInsets.all(isMobile ? 20 : 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(isMobile ? 16 : 20),
            border: Border.all(
              color: color.withOpacity(0.15),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 15,
                offset: const Offset(0, 8),
                spreadRadius: 1,
              ),
              BoxShadow(
                color: color.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: isMobile 
            ? _buildMobileFeatureContent(icon, title, description, color)
            : _buildDesktopFeatureContent(icon, title, description, color),
        ),
      ),
    );
  }

  Widget _buildMobileFeatureContent(IconData icon, String title, String description, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                color,
                color.withOpacity(0.8),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 24,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: AppTheme.heading3.copyWith(
                  fontWeight: FontWeight.w700,
                  color: color,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.textSecondary,
                  height: 1.4,
                  fontSize: 12,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopFeatureContent(IconData icon, String title, String description, Color color) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                color,
                color.withOpacity(0.8),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 32,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          title,
          style: AppTheme.heading3.copyWith(
            fontWeight: FontWeight.w700,
            color: color,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(
          description,
          style: AppTheme.bodyMedium.copyWith(
            color: AppTheme.textSecondary,
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}