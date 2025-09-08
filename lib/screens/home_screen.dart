import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tree_provider.dart';
import '../widgets/modern_navbar.dart';
import '../widgets/hero_section.dart';
import '../widgets/tree_canvas.dart';
import '../widgets/feature_cards.dart';
import '../widgets/modern_footer.dart';
import '../utils/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<TreeProvider>().initializeTree();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          return CustomScrollView(
            controller: _scrollController,
            physics: const ClampingScrollPhysics(),
            slivers: [
              // Modern Navbar
              SliverToBoxAdapter(
                child: ModernNavbar(scrollController: _scrollController),
              ),
              
              // Hero Section
              const SliverToBoxAdapter(
                child: HeroSection(),
              ),
              
              // Demo Section with unified toolbar
              SliverToBoxAdapter(
                child: _buildDemoSection(constraints),
              ),
              
              // Features Section
                SliverToBoxAdapter(
                child: FeatureCards(),
              ),
              
              // About Section
              SliverToBoxAdapter(
                child: _buildAboutSection(constraints),
              ),
              
              // Footer
              SliverToBoxAdapter(
                child: ModernFooter(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDemoSection(BoxConstraints parentConstraints) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenSize = MediaQuery.of(context).size;
        final screenWidth = screenSize.width;
        final screenHeight = screenSize.height;
        
        // Responsive breakpoints
        final isVerySmall = screenWidth < 320;
        final isSmall = screenWidth < 600;
        final isTablet = screenWidth >= 600 && screenWidth < 1024;
        final isDesktop = screenWidth >= 1024;
        
        return Container(
          width: double.infinity,
          constraints: BoxConstraints(
            minHeight: 400,
            maxWidth: screenWidth,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: isVerySmall ? 4 : (isSmall ? 8 : (isTablet ? 12 : 16)),
            vertical: isVerySmall ? 12 : (isSmall ? 16 : (isTablet ? 20 : 24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Demo Header
              Container(
                width: double.infinity,
                constraints: BoxConstraints(
                  maxWidth: isDesktop ? 1200 : screenWidth - 32,
                ),
                margin: EdgeInsets.only(
                  bottom: isVerySmall ? 8 : (isSmall ? 12 : (isTablet ? 16 : 20)),
                ),
                child: _buildDemoHeader(screenWidth),
              ),
              
              // Main Visualizer with single unified toolbar
              Flexible(
                child: Container(
                  width: double.infinity,
                  constraints: BoxConstraints(
                    maxWidth: isDesktop ? 1200 : screenWidth - 32,
                    minHeight: isVerySmall ? 280 : (isSmall ? 320 : (isTablet ? 400 : 450)),
                    maxHeight: screenHeight * 0.75,
                  ),
                  child: _buildMainVisualizerSection(screenWidth, screenHeight),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDemoHeader(double screenWidth) {
    final isVerySmall = screenWidth < 320;
    final isSmall = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1024;
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Section Badge
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: isVerySmall ? 6 : (isSmall ? 8 : (isTablet ? 10 : 12)),
            vertical: isVerySmall ? 3 : (isSmall ? 4 : 5),
          ),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(isVerySmall ? 12 : (isSmall ? 14 : 16)),
            border: Border.all(
              color: AppTheme.primaryColor.withOpacity(0.3),
            ),
          ),
          child: Text(
            '🎮 Interactive Demo',
            style: TextStyle(
              color: AppTheme.primaryColor,
              fontWeight: FontWeight.w600,
              fontSize: isVerySmall ? 8 : (isSmall ? 9 : (isTablet ? 10 : 11)),
            ),
          ),
        ),
        
        SizedBox(height: isVerySmall ? 4 : (isSmall ? 6 : (isTablet ? 8 : 10))),
        
        // Main title
        Flexible(
          child: Text(
            'Try Building Your Tree',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isVerySmall ? 16 : (isSmall ? 18 : (isTablet ? 22 : (screenWidth < 768 ? 26 : 30))),
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
              height: 1.2,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        
        SizedBox(height: isVerySmall ? 3 : (isSmall ? 4 : (isTablet ? 6 : 8))),
        
        // Description
        Flexible(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: isVerySmall ? 8 : (isSmall ? 12 : 0)),
            child: Text(
              isVerySmall 
                ? 'Tap nodes • Use toolbar controls'
                : isSmall
                  ? 'Tap nodes • Use floating toolbar • Long press to delete'
                  : 'Click nodes to select • Use floating toolbar • Long press to delete • Zoom and pan',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: isVerySmall ? 9 : (isSmall ? 10 : (isTablet ? 11 : 12)),
                height: 1.3,
              ),
              maxLines: isVerySmall ? 2 : 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMainVisualizerSection(double screenWidth, double screenHeight) {
    return LayoutBuilder(
      builder: (context, localConstraints) {
        final isVerySmall = screenWidth < 320;
        final isSmall = screenWidth < 600;
        final isTablet = screenWidth >= 600 && screenWidth < 1024;
        
        // Safe dimensions
        final maxWidth = localConstraints.maxWidth;
        final maxHeight = localConstraints.maxHeight;
        
        final borderRadius = isVerySmall ? 8.0 : (isSmall ? 10.0 : (isTablet ? 12.0 : 16.0));
        final containerPadding = isVerySmall ? 4.0 : (isSmall ? 6.0 : (isTablet ? 8.0 : 10.0));
        
        // Adaptive control panel height
        final controlPanelHeight = isVerySmall ? 80.0 : (isSmall ? 100.0 : (isTablet ? 120.0 : 140.0));
        
        // Calculate canvas height
        final availableHeight = maxHeight - controlPanelHeight - (containerPadding * 3);
        final minCanvasHeight = isVerySmall ? 180.0 : (isSmall ? 220.0 : (isTablet ? 280.0 : 320.0));
        final maxCanvasHeight = availableHeight > 0 ? availableHeight : minCanvasHeight;
        final canvasHeight = maxCanvasHeight.clamp(minCanvasHeight, screenHeight * 0.6);
        
        final totalHeight = controlPanelHeight + canvasHeight + (containerPadding * 2);
        
        return Container(
          width: maxWidth,
          height: totalHeight,
          margin: EdgeInsets.symmetric(
            horizontal: isVerySmall ? 1 : (isSmall ? 2 : (isTablet ? 3 : 4)),
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                const Color(0xFFF8FAFC),
                AppTheme.primaryColor.withOpacity(0.02),
              ],
              stops: const [0.0, 0.7, 1.0],
            ),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: AppTheme.primaryColor.withOpacity(0.15),
              width: 0.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: isVerySmall ? 4 : (isSmall ? 6 : 8),
                offset: Offset(0, isVerySmall ? 2 : (isSmall ? 3 : 4)),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Control Panel
              SizedBox(
                width: maxWidth,
                height: controlPanelHeight,
                child: _buildControlPanel(screenWidth, containerPadding),
              ),
              
              // Tree Canvas with SINGLE Unified Toolbar
              Expanded(
                child: Container(
                  width: maxWidth - (containerPadding * 2),
                  margin: EdgeInsets.symmetric(horizontal: containerPadding),
                  child: Stack(
                    clipBehavior: Clip.hardEdge,
                    children: [
                      // Canvas Container
                      Container(
                        width: double.infinity,
                        height: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(borderRadius - 2),
                          border: Border.all(
                            color: AppTheme.primaryColor.withOpacity(0.1),
                            width: 0.5,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(borderRadius - 2),
                          child: const TreeCanvas(),
                        ),
                      ),
                      
                      // SINGLE UNIFIED FLOATING TOOLBAR (No duplicates)
                      _buildUnifiedFloatingToolbar(screenWidth),
                    ],
                  ),
                ),
              ),
              
              SizedBox(height: containerPadding),
            ],
          ),
        );
      },
    );
  }

  Widget _buildControlPanel(double screenWidth, double padding) {
    return Consumer<TreeProvider>(
      builder: (context, treeProvider, child) {
        final isVerySmall = screenWidth < 320;
        final isSmall = screenWidth < 600;
        final isTablet = screenWidth >= 600 && screenWidth < 1024;
        
        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.topRight,
              colors: [Colors.white, Color(0xFFFAFBFC)],
            ),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(isVerySmall ? 8 : (isSmall ? 10 : 12)),
              topRight: Radius.circular(isVerySmall ? 8 : (isSmall ? 10 : 12)),
            ),
            border: Border.all(
              color: AppTheme.primaryColor.withOpacity(0.1),
              width: 0.5,
            ),
          ),
          padding: EdgeInsets.all(isVerySmall ? 4 : (isSmall ? 6 : (isTablet ? 8 : 10))),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title and Reset Button Row
              Flexible(
                child: Row(
                  children: [
                    // Icon
                    Container(
                      padding: EdgeInsets.all(isVerySmall ? 2 : (isSmall ? 3 : 4)),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                        ),
                        borderRadius: BorderRadius.circular(isVerySmall ? 4 : 6),
                      ),
                      child: Icon(
                        Icons.account_tree,
                        color: Colors.white,
                        size: isVerySmall ? 8 : (isSmall ? 10 : (isTablet ? 12 : 14)),
                      ),
                    ),
                    
                    SizedBox(width: isVerySmall ? 4 : (isSmall ? 6 : 8)),
                    
                    // Title
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              'Tree Builder',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: isVerySmall ? 8 : (isSmall ? 9 : (isTablet ? 10 : 12)),
                                color: AppTheme.textPrimary,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                          if (!isVerySmall)
                            Flexible(
                              child: Text(
                                isSmall ? 'Use floating toolbar' : 'Use floating toolbar to control tree',
                                style: TextStyle(
                                  fontSize: isSmall ? 7 : (isTablet ? 8 : 9),
                                  color: AppTheme.textSecondary,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                        ],
                      ),
                    ),
                    
                    // Reset Button (moved from toolbar to avoid duplication)
                    SizedBox(
                      width: isVerySmall ? 40 : (isSmall ? 50 : (isTablet ? 60 : 70)),
                      height: isVerySmall ? 20 : (isSmall ? 24 : (isTablet ? 28 : 32)),
                      child: ElevatedButton(
                        onPressed: () => _resetTree(context.read<TreeProvider>()),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.warningColor,
                          foregroundColor: Colors.white,
                          elevation: 1,
                          padding: EdgeInsets.symmetric(horizontal: isVerySmall ? 2 : 4),
                          textStyle: TextStyle(fontSize: isVerySmall ? 7 : (isSmall ? 8 : 9)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(isVerySmall ? 4 : 6),
                          ),
                        ),
                        child: Text(isVerySmall ? 'Reset' : 'Reset'),
                      ),
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: isVerySmall ? 3 : (isSmall ? 4 : 6)),
              
              // Stats Section
              Flexible(
                child: _buildCompactStats(treeProvider, screenWidth),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCompactStats(TreeProvider treeProvider, double screenWidth) {
    final isVerySmall = screenWidth < 320;
    final isSmall = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1024;
    
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isVerySmall ? 3 : (isSmall ? 4 : 6),
        vertical: isVerySmall ? 2 : (isSmall ? 3 : 4),
      ),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(isVerySmall ? 4 : 6),
        border: Border.all(
          color: AppTheme.primaryColor.withOpacity(0.1),
          width: 0.5,
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: _buildStatItem(
                'Nodes',
                '${treeProvider.nodeCount}',
                AppTheme.primaryColor,
                screenWidth,
              ),
            ),
            _buildStatDivider(),
            Expanded(
              child: _buildStatItem(
                'Active',
                _truncateLabel(treeProvider.activeNode?.label ?? 'None', screenWidth),
                AppTheme.secondaryColor,
                screenWidth,
              ),
            ),
            _buildStatDivider(),
            Expanded(
              child: _buildStatItem(
                'Depth',
                '${treeProvider.getMaxDepth()}',
                AppTheme.accentColor,
                screenWidth,
              ),
            ),
            if (!isVerySmall && !isSmall) ...[
              _buildStatDivider(),
              Expanded(
                child: _buildStatItem(
                  'Status',
                  treeProvider.root?.isValidTree() == true ? 'Valid' : 'Invalid',
                  treeProvider.root?.isValidTree() == true 
                    ? AppTheme.successColor 
                    : AppTheme.errorColor,
                  screenWidth,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color, double screenWidth) {
    final isVerySmall = screenWidth < 320;
    final isSmall = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1024;
    
    return Container(
      padding: EdgeInsets.symmetric(vertical: isVerySmall ? 1 : 2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: isVerySmall ? 4 : (isSmall ? 5 : 6),
                  height: isVerySmall ? 4 : (isSmall ? 5 : 6),
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 2),
                Flexible(
                  child: Text(
                    value,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w700,
                      fontSize: isVerySmall ? 7 : (isSmall ? 8 : (isTablet ? 9 : 10)),
                    ),
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: isVerySmall ? 1 : 2),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
                fontSize: isVerySmall ? 6 : (isSmall ? 7 : (isTablet ? 8 : 9)),
              ),
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatDivider() {
    return Container(
      width: 0.5,
      height: 12,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      color: AppTheme.primaryColor.withOpacity(0.2),
    );
  }

  // UNIFIED FLOATING TOOLBAR - All controls in one place
  Widget _buildUnifiedFloatingToolbar(double screenWidth) {
    return Consumer<TreeProvider>(
      builder: (context, treeProvider, child) {
        final isVerySmall = screenWidth < 320;
        final isSmall = screenWidth < 600;
        final isTablet = screenWidth >= 600 && screenWidth < 1024;
        
        return Positioned(
          top: isVerySmall ? 6 : (isSmall ? 8 : (isTablet ? 10 : 12)),
          right: isVerySmall ? 6 : (isSmall ? 8 : (isTablet ? 10 : 12)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Add Node Button (Primary Action)
              Material(
                elevation: treeProvider.activeNode != null ? 6 : 3,
                borderRadius: BorderRadius.circular(isVerySmall ? 12 : (isSmall ? 14 : (isTablet ? 16 : 18))),
                shadowColor: AppTheme.primaryColor.withOpacity(0.3),
                child: Container(
                  constraints: BoxConstraints(
                    minWidth: isVerySmall ? 60 : (isSmall ? 80 : (isTablet ? 100 : 120)),
                    maxWidth: isVerySmall ? 100 : (isSmall ? 120 : (isTablet ? 140 : 160)),
                    minHeight: isVerySmall ? 28 : (isSmall ? 32 : (isTablet ? 36 : 40)),
                    maxHeight: isVerySmall ? 36 : (isSmall ? 40 : (isTablet ? 44 : 48)),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: isVerySmall ? 6 : (isSmall ? 8 : (isTablet ? 10 : 12)),
                    vertical: isVerySmall ? 4 : (isSmall ? 5 : (isTablet ? 6 : 7)),
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: treeProvider.activeNode != null
                        ? [AppTheme.primaryColor, AppTheme.secondaryColor]
                        : [Colors.grey.shade400, Colors.grey.shade500],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(isVerySmall ? 12 : (isSmall ? 14 : (isTablet ? 16 : 18))),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                      width: 0.5,
                    ),
                  ),
                  child: InkWell(
                    onTap: treeProvider.activeNode != null
                      ? () => _addChildNodeFloating(treeProvider)
                      : null,
                    borderRadius: BorderRadius.circular(isVerySmall ? 12 : (isSmall ? 14 : (isTablet ? 16 : 18))),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: EdgeInsets.all(isVerySmall ? 1 : 2),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: Icon(
                            Icons.add,
                            color: Colors.white,
                            size: isVerySmall ? 10 : (isSmall ? 12 : (isTablet ? 14 : 16)),
                          ),
                        ),
                        
                        const SizedBox(width: 4),
                        
                        Flexible(
                          child: Text(
                            treeProvider.activeNode != null 
                              ? (isVerySmall ? 'Add' : 'Add Node') 
                              : (isVerySmall ? 'Select' : 'Select'),
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: isVerySmall ? 7 : (isSmall ? 8 : (isTablet ? 9 : 10)),
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              
              SizedBox(height: isVerySmall ? 6 : (isSmall ? 8 : 10)),
              
              // Zoom and Control Buttons Panel
              // Material(
              //   elevation: 4,
              //   borderRadius: BorderRadius.circular(isVerySmall ? 10 : (isSmall ? 12 : 14)),
              //   shadowColor: Colors.black.withOpacity(0.1),
              //   child: Container(
              //     padding: EdgeInsets.all(isVerySmall ? 4 : (isSmall ? 6 : 8)),
              //     decoration: BoxDecoration(
              //       color: Colors.white,
              //       borderRadius: BorderRadius.circular(isVerySmall ? 10 : (isSmall ? 12 : 14)),
              //       border: Border.all(
              //         color: AppTheme.primaryColor.withOpacity(0.1),
              //         width: 0.5,
              //       ),
              //     ),
              //     child: Column(
              //       mainAxisSize: MainAxisSize.min,
              //       children: [
              //         // Zoom In
              //         _buildToolbarButton(
              //           Icons.add,
              //           'Zoom In',
              //           () => _handleZoomIn(),
              //           screenWidth,
              //         ),
                      
              //         SizedBox(height: isVerySmall ? 4 : 6),
                      
              //         // Zoom Out
              //         _buildToolbarButton(
              //           Icons.remove,
              //           'Zoom Out',
              //           () => _handleZoomOut(),
              //           screenWidth,
              //         ),
                      
              //         SizedBox(height: isVerySmall ? 4 : 6),
                      
              //         // Fit to Screen / Fullscreen
              //         _buildToolbarButton(
              //           Icons.center_focus_strong,
              //           'Fit Screen',
              //           () => _handleFitToScreen(),
              //           screenWidth,
              //         ),
                      
              //         SizedBox(height: isVerySmall ? 4 : 6),
                      
              //         // Reset View
              //         _buildToolbarButton(
              //           Icons.refresh,
              //           'Reset View',
              //           () => _handleResetView(),
              //           screenWidth,
              //         ),
              //       ],
              //     ),
              //   ),
              // ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildToolbarButton(IconData icon, String tooltip, VoidCallback onPressed, double screenWidth) {
    final isVerySmall = screenWidth < 320;
    final isSmall = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1024;
    
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(isVerySmall ? 6 : (isSmall ? 8 : 10)),
          child: Container(
            width: isVerySmall ? 28 : (isSmall ? 32 : (isTablet ? 36 : 40)),
            height: isVerySmall ? 28 : (isSmall ? 32 : (isTablet ? 36 : 40)),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(isVerySmall ? 6 : (isSmall ? 8 : 10)),
              color: Colors.grey.shade50,
              border: Border.all(
                color: AppTheme.primaryColor.withOpacity(0.1),
                width: 0.5,
              ),
            ),
            child: Icon(
              icon,
              color: AppTheme.primaryColor,
              size: isVerySmall ? 12 : (isSmall ? 14 : (isTablet ? 16 : 18)),
            ),
          ),
        ),
      ),
    );
  }

  String _truncateLabel(String label, double width) {
    final maxLength = width < 320 ? 3 : (width < 600 ? 4 : (width < 1024 ? 5 : 6));
    if (label.length > maxLength) {
      return '${label.substring(0, maxLength)}...';
    }
    return label;
  }

  Widget _buildAboutSection(BoxConstraints constraints) {
    return LayoutBuilder(
      builder: (context, localConstraints) {
        final screenSize = MediaQuery.of(context).size;
        final isVerySmall = screenSize.width < 320;
        final isSmall = screenSize.width < 600;
        final isTablet = screenSize.width >= 600 && screenSize.width < 1024;
        
        return Container(
          width: double.infinity,
          constraints: BoxConstraints(
            minHeight: 150,
            maxWidth: screenSize.width,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: isVerySmall ? 8 : (isSmall ? 12 : (isTablet ? 16 : 20)),
            vertical: isVerySmall ? 20 : (isSmall ? 24 : (isTablet ? 32 : 40)),
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppTheme.primaryColor.withOpacity(0.02),
                Colors.white,
              ],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                constraints: BoxConstraints(
                  maxWidth: screenSize.width > 700 ? 700 : screenSize.width - 40,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        'Built with Modern Technologies',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: isVerySmall ? 14 : (isSmall ? 16 : (isTablet ? 20 : 24)),
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                          height: 1.2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(height: isVerySmall ? 4 : (isSmall ? 6 : (isTablet ? 8 : 10))),
                    Flexible(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: isVerySmall ? 8 : 0),
                        child: Text(
                          'Optimized for performance, accessibility, and developer experience',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: isVerySmall ? 9 : (isSmall ? 10 : (isTablet ? 11 : 12)),
                            height: 1.3,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: isVerySmall ? 12 : (isSmall ? 16 : (isTablet ? 20 : 24))),
              
              // Tech Grid
              Container(
                constraints: BoxConstraints(
                  maxWidth: screenSize.width > 800 ? 800 : screenSize.width - 40,
                ),
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: isVerySmall ? 2 : (isSmall ? 2 : 4),
                  crossAxisSpacing: isVerySmall ? 4 : (isSmall ? 6 : (isTablet ? 8 : 10)),
                  mainAxisSpacing: isVerySmall ? 4 : (isSmall ? 6 : (isTablet ? 8 : 10)),
                  childAspectRatio: isVerySmall ? 1.2 : (isSmall ? 1.1 : (isTablet ? 1.0 : 0.9)),
                  children: [
                    _buildTechCard('Flutter', isVerySmall ? 'UI' : 'Cross-Platform', Icons.flutter_dash, AppTheme.primaryColor, isVerySmall, isSmall, isTablet),
                    _buildTechCard('Dart', isVerySmall ? 'Lang' : 'Language', Icons.code, AppTheme.secondaryColor, isVerySmall, isSmall, isTablet),
                    _buildTechCard('Provider', isVerySmall ? 'State' : 'State Mgmt', Icons.settings, AppTheme.accentColor, isVerySmall, isSmall, isTablet),
                    _buildTechCard('Paint', isVerySmall ? 'Gfx' : 'Graphics', Icons.brush, AppTheme.successColor, isVerySmall, isSmall, isTablet),
                  ],
                ),
              ),
              
              SizedBox(height: isVerySmall ? 12 : (isSmall ? 16 : (isTablet ? 20 : 24))),
              
              // Developer Info
              Container(
                constraints: BoxConstraints(
                  maxWidth: screenSize.width > 500 ? 500 : screenSize.width - 40,
                ),
                padding: EdgeInsets.all(isVerySmall ? 8 : (isSmall ? 10 : (isTablet ? 12 : 14))),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.primaryColor.withOpacity(0.1)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: isVerySmall || isSmall
                  ? _buildMobileDeveloperInfo(isVerySmall)
                  : _buildDesktopDeveloperInfo(isTablet),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMobileDeveloperInfo(bool isVerySmall) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.all(isVerySmall ? 4 : 6),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(
            Icons.person,
            color: AppTheme.primaryColor,
            size: isVerySmall ? 12 : 16,
          ),
        ),
        SizedBox(height: isVerySmall ? 4 : 6),
        Flexible(
          child: Text(
            'Developed by Ravi Makwana',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: isVerySmall ? 9 : 11,
              color: AppTheme.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        SizedBox(height: isVerySmall ? 2 : 3),
        Flexible(
          child: Text(
            'Full-stack developer passionate about beautiful user experiences',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.textSecondary,
              height: 1.2,
              fontSize: isVerySmall ? 7 : 9,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopDeveloperInfo(bool isTablet) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(isTablet ? 6 : 8),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(
            Icons.person,
            color: AppTheme.primaryColor,
            size: isTablet ? 16 : 20,
          ),
        ),
        SizedBox(width: isTablet ? 8 : 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  'Developed by Ravi Makwana',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: isTablet ? 11 : 13,
                    color: AppTheme.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 2),
              Flexible(
                child: Text(
                  'Full-stack developer passionate about beautiful user experiences',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: isTablet ? 9 : 10,
                    height: 1.2,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTechCard(String title, String description, IconData icon, Color color, bool isVerySmall, bool isSmall, bool isTablet) {
    return Container(
      padding: EdgeInsets.all(isVerySmall ? 4 : (isSmall ? 6 : (isTablet ? 8 : 10))),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.2), width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Icon(
              icon, 
              color: color, 
              size: isVerySmall ? 12 : (isSmall ? 14 : (isTablet ? 16 : 18))
            ),
          ),
          SizedBox(height: isVerySmall ? 2 : (isSmall ? 3 : 4)),
          Flexible(
            child: Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: color,
                fontSize: isVerySmall ? 7 : (isSmall ? 8 : (isTablet ? 9 : 10)),
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          SizedBox(height: isVerySmall ? 1 : 2),
          Flexible(
            child: Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.textSecondary,
                height: 1.1,
                fontSize: isVerySmall ? 6 : (isSmall ? 7 : (isTablet ? 8 : 9)),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // Tree Operations
  void _addChildNodeFloating(TreeProvider treeProvider) {
    if (treeProvider.activeNode != null) {
      final activeLabel = treeProvider.activeNode!.label;
      treeProvider.addChildToActiveNode();
      _showSnackBar(
        'Added child to "$activeLabel"',
        AppTheme.successColor,
        Icons.add_circle,
      );
    }
  }

  void _resetTree(TreeProvider treeProvider) {
    treeProvider.reset();
    _showSnackBar(
      'Tree reset successfully',
      AppTheme.successColor,
      Icons.check_circle,
    );
  }

  // Zoom and View Controls (implement these based on your TreeCanvas)
  void _handleZoomIn() {
    // Implement zoom in functionality
    // This should communicate with your TreeCanvas widget
    _showSnackBar('Zoom In', AppTheme.primaryColor, Icons.zoom_in);
  }

  void _handleZoomOut() {
    // Implement zoom out functionality
    _showSnackBar('Zoom Out', AppTheme.primaryColor, Icons.zoom_out);
  }

  void _handleFitToScreen() {
    // Implement fit to screen functionality
    _showSnackBar('Fit to Screen', AppTheme.primaryColor, Icons.center_focus_strong);
  }

  void _handleResetView() {
    // Implement reset view functionality
    _showSnackBar('View Reset', AppTheme.primaryColor, Icons.refresh);
  }

  void _showSnackBar(String message, Color color, IconData icon) {
    final width = MediaQuery.of(context).size.width;
    final isVerySmall = width < 320;
    final isSmall = width < 600;
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: isVerySmall ? 10 : (isSmall ? 12 : 14)),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  message,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    fontSize: isVerySmall ? 8 : (isSmall ? 9 : 10),
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ],
          ),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
          margin: EdgeInsets.all(isVerySmall ? 4 : (isSmall ? 6 : 8)),
          duration: const Duration(seconds: 2),
          elevation: 2,
        ),
      );
    }
  }
}