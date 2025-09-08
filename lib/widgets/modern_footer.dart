import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class ModernFooter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      decoration: BoxDecoration(
        color: AppTheme.footerBackground,
      ),
      child: Center(
        child: Container(
          constraints: BoxConstraints(maxWidth: 1200),
          child: Column(
            children: [
              // Main Footer Content
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Logo and Description
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.account_tree,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Tree Visualizer',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        Text(
                          'An interactive tool for building and visualizing tree data structures. Perfect for education, prototyping, and algorithm development.',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.footerText,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  SizedBox(width: 48),
                  
                  // Quick Links
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Quick Links',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 16),
                        _buildFooterLink('Features'),
                        _buildFooterLink('Documentation'),
                        _buildFooterLink('Examples'),
                        _buildFooterLink('GitHub'),
                      ],
                    ),
                  ),
                  
                  // Developer
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Developer',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 16),
                        _buildFooterLink('Ravi Makwana'),
                        _buildFooterLink('Portfolio'),
                        _buildFooterLink('Other Projects'),
                        _buildFooterLink('Contact'),
                      ],
                    ),
                  ),
                  
                  // Tech Stack
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Built With',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 16),
                        _buildTechBadge('Flutter'),
                        _buildTechBadge('Dart'),
                        _buildTechBadge('Custom Paint'),
                        _buildTechBadge('Provider'),
                      ],
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: 32),
              Divider(color: AppTheme.footerText.withOpacity(0.2)),
              SizedBox(height: 24),
              
              // Bottom Footer
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '© 2025 Ravi Makwana. All rights reserved.',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.footerText,
                    ),
                  ),
                  
                  Row(
                    children: [
                      _buildSocialIcon(Icons.code, 'GitHub'),
                      SizedBox(width: 12),
                      _buildSocialIcon(Icons.link, 'Portfolio'),
                      SizedBox(width: 12),
                      _buildSocialIcon(Icons.email, 'Contact'),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFooterLink(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () {
          // Add navigation logic
        },
        child: Text(
          text,
          style: TextStyle(
            fontSize: 14,
            color: AppTheme.footerText,
          ),
        ),
      ),
    );
  }

  Widget _buildTechBadge(String tech) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.primaryColor.withOpacity(0.3),
        ),
      ),
      child: Text(
        tech,
        style: TextStyle(
          fontSize: 12,
          color: AppTheme.primaryColor.withOpacity(0.9),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildSocialIcon(IconData icon, String tooltip) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: () {
          // Add social link logic
        },
        child: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: AppTheme.footerText,
            size: 20,
          ),
        ),
      ),
    );
  }
}