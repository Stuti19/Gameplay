import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gameplay/widgets/ThemeAwareBackground.dart';
import 'game_library.dart';
import 'controller_navigation.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool showSettings = false;

  void toggleSettings() {
    setState(() {
      showSettings = !showSettings;
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        SystemNavigator.pop();
        return false;
      },
      child: ControllerNavigation(
        onBack: () => SystemNavigator.pop(),
        onNext: () {
          // Define global action for A here if needed
        },
        onNavigate: (dx, dy) {
          // Optionally handle navigation at the HomeScreen level
        },
        child: Scaffold(
          body: Stack(
            children: [
              ThemeAwareBackground(
                child: GameLibrary(),
              ),
              Positioned(
                right: 10,
                top: MediaQuery.of(context).size.height * 0.01,
                child: Column(
                  children: [
                    FloatingActionButton(
                      mini: true,
                      backgroundColor: Colors.black.withOpacity(0.7),
                      foregroundColor: Colors.white,
                      child: Icon(Icons.settings),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => SettingsScreen()),
                        );
                      },
                      tooltip: 'Settings',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}