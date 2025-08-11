import 'package:flutter/material.dart';
import 'settings_screen.dart';
import 'home_screen.dart';
import 'welcome_screen.dart';
import 'main.dart';

// Define routes for the app
final Map<String, WidgetBuilder> appRoutes = {
  '/': (context) => ControllerOverlayDemo(),
  '/settings': (context) => SettingsScreen(),
  '/welcome': (context) => WelcomeScreen(),
};