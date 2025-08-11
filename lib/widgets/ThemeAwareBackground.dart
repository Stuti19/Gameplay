import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import 'AnimatedGradientBackground.dart';
import 'DarkAnimatedGradientBackground.dart';

class ThemeAwareBackground extends StatelessWidget {
  final Widget child;

  const ThemeAwareBackground({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        if (themeProvider.isDarkTheme) {
          return DarkAnimatedGradientBackground(child: child);
        } else {
          return AnimatedGradientBackground(child: child);
        }
      },
    );
  }
}