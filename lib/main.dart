import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/tree_provider.dart';
import 'screens/home_screen.dart';
import 'utils/app_theme.dart';

void main() {
  runApp(const GraphBuilderApp());
}

class GraphBuilderApp extends StatelessWidget {
  const GraphBuilderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => TreeProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Graph Builder - Interactive Tree Visualizer',
        theme: AppTheme.lightTheme,
        home: const HomeScreen(),
        debugShowCheckedModeBanner: false,
        
        // App metadata
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(1.0), // Prevent system text scaling
            ),
            child: child!,
          );
        },
      ),
    );
  }
}