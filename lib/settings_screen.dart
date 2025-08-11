import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'widgets/ThemeAwareBackground.dart';
import 'providers/theme_provider.dart';
import 'providers/controller_provider.dart';
import 'welcome_screen.dart';
import 'test_scraper.dart';
import 'controller_navigation_wrapper.dart';
import 'controller_navigation.dart';
import 'home_screen.dart';

class SettingsScreen extends StatefulWidget {
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int _selectedIndex = 0;
  int _activeContentIndex = 0; // Track which content to show on right
  bool _isNavigating = false;

  final List<String> _menuItems = [
    'Theme',
    'User Guide',
    'Getting Started',
    'Selected Controller',
    'Help & Support',
  ];

  final List<IconData> _menuIcons = [
    Icons.palette,
    Icons.help_outline,
    Icons.play_arrow,
    Icons.gamepad,
    Icons.support_agent,
  ];

  void _onMenuItemTapped(int index) {
    if (index == 2) {
      // Navigate directly to WelcomeScreen on "Getting Started"
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => WelcomeScreen()),
        (route) => false,
      );
    } else {
      setState(() {
        _selectedIndex = index;
        _activeContentIndex = index;
      });
    }
  }

  void _onSupportOptionTapped(String option) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$option clicked'),
        backgroundColor: Colors.black87,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Prevent accidental back navigation
        return true;
      },
      child: ControllerNavigationWrapper(
        onBack: () {
          Navigator.of(context).pop();
        },
        onNavigate: (dx, dy) {
          if (dy != 0 && !_isNavigating) {
            int newIndex = _selectedIndex + (dy > 0 ? 1 : -1);
            if (newIndex >= 0 && newIndex < _menuItems.length) {
              setState(() {
                _selectedIndex = newIndex;
              });
            }
          }
        },
        onNext: () {
          if (_selectedIndex == 2) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => WelcomeScreen()),
              (route) => false,
            );
          } else {
            // Just update content, don't interfere with theme navigation
            setState(() {
              _activeContentIndex = _selectedIndex;
            });
          }
        },
        child: ThemeAwareBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              title: Consumer<ThemeProvider>(
                builder: (context, themeProvider, child) {
                  return Text('Settings',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: themeProvider.isDarkTheme ? Colors.white : Colors.black));
                },
              ),
              backgroundColor: Colors.transparent,
              elevation: 0,
            ),
            body: SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height -
                      kToolbarHeight -
                      MediaQuery.of(context).padding.top -
                      MediaQuery.of(context).padding.bottom,
                ),
                child: Row(
                  children: [
                    // Left sidebar
                    Container(
                      width: 250,
                      padding: EdgeInsets.only(top: 0, bottom: 15, left: 15, right: 15),
                      child: Column(
                        children: [
                          for (int i = 0; i < _menuItems.length; i++)
                            Container(
                              margin: EdgeInsets.only(bottom: 2),
                              child: Consumer<ThemeProvider>(
                                builder: (context, themeProvider, child) {
                                  return ListTile(
                                    selected: _selectedIndex == i,
                                    leading: Icon(
                                      _menuIcons[i],
                                      color:
                                          themeProvider.isDarkTheme ? Colors.white : Colors.black,
                                      size: 18,
                                    ),
                                    title: Text(
                                      _menuItems[i],
                                      style: TextStyle(
                                        color: themeProvider.isDarkTheme
                                            ? Colors.white
                                            : Colors.black,
                                        fontSize: 17,
                                      ),
                                    ),
                                    onTap: () => _onMenuItemTapped(i),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    tileColor: _selectedIndex == i
                                        ? (themeProvider.isDarkTheme
                                            ? Colors.white.withOpacity(0.2)
                                            : Colors.black.withOpacity(0.1))
                                        : Colors.transparent,
                                    contentPadding:
                                        EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                                  );
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                    // Right content area
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.only(top: 0, bottom: 15, left: 15, right: 15),
                        child: _buildRightContent(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRightContent() {
    switch (_activeContentIndex) {
      case 0: // Theme
        return Consumer<ThemeProvider>(
          builder: (context, themeProvider, child) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  'Choose Theme',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: themeProvider.isDarkTheme ? Colors.white : Colors.black,
                  ),
                ),
                SizedBox(height: 15),
                RadioListTile<bool>(
                  title: Text('Light Theme',
                      style: TextStyle(
                          color: themeProvider.isDarkTheme ? Colors.white : Colors.black)),
                  value: false,
                  groupValue: themeProvider.isDarkTheme,
                  onChanged: (bool? value) {
                    if (value != null) {
                      themeProvider.setTheme(false);
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (context) => HomeScreen()),
                        (route) => false,
                      );
                    }
                  },
                  activeColor: themeProvider.isDarkTheme ? Colors.white : Colors.black,
                ),
                RadioListTile<bool>(
                  title: Text('Dark Theme',
                      style: TextStyle(
                          color: themeProvider.isDarkTheme ? Colors.white : Colors.black)),
                  value: true,
                  groupValue: themeProvider.isDarkTheme,
                  onChanged: (bool? value) {
                    if (value != null) {
                      themeProvider.setTheme(true);
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (context) => HomeScreen()),
                        (route) => false,
                      );
                    }
                  },
                  activeColor: themeProvider.isDarkTheme ? Colors.white : Colors.black,
                ),
              ],
            );
          },
        );
      case 1: // User Guide
        return Consumer<ThemeProvider>(
          builder: (context, themeProvider, child) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  'User Guide',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: themeProvider.isDarkTheme ? Colors.white : Colors.black,
                  ),
                ),
                SizedBox(height: 15),
                Text(
                  'User Guide content will be displayed here',
                  style: TextStyle(
                      color: themeProvider.isDarkTheme ? Colors.white : Colors.black, fontSize: 18),
                ),
              ],
            );
          },
        );
      case 2: // Getting Started
        // Note: This won't appear now since tapping Getting Started navigates away
        return Consumer<ThemeProvider>(
          builder: (context, themeProvider, child) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  'Getting Started',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: themeProvider.isDarkTheme ? Colors.white : Colors.black,
                  ),
                ),
                SizedBox(height: 15),
                Text(
                  'Press A to go to the Welcome Screen',
                  style: TextStyle(
                      color: themeProvider.isDarkTheme ? Colors.white : Colors.black, fontSize: 18),
                ),
              ],
            );
          },
        );
      case 3: // Selected Controller
        return Consumer<ThemeProvider>(
          builder: (context, themeProvider, child) {
            final controllerProvider = Provider.of<ControllerProvider>(context);
            return Align(
              alignment: Alignment.topLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Connected Controller',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: themeProvider.isDarkTheme ? Colors.white : Colors.black,
                    ),
                  ),
                  SizedBox(height: 15),
                  Container(
                    padding: EdgeInsets.all(18),
                    margin: EdgeInsets.only(left: 25),
                    decoration: BoxDecoration(
                      color: themeProvider.isDarkTheme
                          ? Colors.white.withOpacity(0.1)
                          : Colors.black.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: themeProvider.isDarkTheme
                              ? Colors.white30
                              : Colors.black.withOpacity(0.3),
                          width: 1),
                    ),
                    child: Column(
                      children: [
                        Image.asset(
                          controllerProvider.selectedController == 'spinbot'
                              ? 'assets/controller.png'
                              : 'assets/other_controller.png',
                          width: 120,
                          height: 120,
                          fit: BoxFit.contain,
                        ),
                        SizedBox(height: 6),
                        Text(
                          controllerProvider.selectedController == 'spinbot'
                              ? 'SpinBot Controller'
                              : 'Other Controller',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: themeProvider.isDarkTheme ? Colors.white : Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      case 4: // Help & Support
        return Consumer<ThemeProvider>(
          builder: (context, themeProvider, child) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  'How can we help you?',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: themeProvider.isDarkTheme ? Colors.white : Colors.black,
                  ),
                ),
                SizedBox(height: 15),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildSupportOption(
                            'Contact Us', Icons.email, 'Get in touch with our support team', themeProvider),
                        _buildSupportOption(
                            'Give Feedback', Icons.feedback, 'Share your thoughts and suggestions', themeProvider),
                        _buildSupportOption(
                            'FAQ', Icons.help, 'Frequently asked questions', themeProvider),
                        _buildSupportOption(
                            'About Us', Icons.info, 'Learn more about SpinBot', themeProvider),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        );
      default:
        return Consumer<ThemeProvider>(
          builder: (context, themeProvider, child) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  'Select an option from the menu',
                  style: TextStyle(
                    color: themeProvider.isDarkTheme ? Colors.white : Colors.black,
                    fontSize: 18,
                  ),
                ),
              ],
            );
          },
        );
    }
  }

  Widget _buildSupportOption(String title, IconData icon, String subtitle, ThemeProvider themeProvider) {
    return Container(
      margin: EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: themeProvider.isDarkTheme ? Colors.white : Colors.black, size: 24),
        title: Text(
          title,
          style: TextStyle(
            color: themeProvider.isDarkTheme ? Colors.white : Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: themeProvider.isDarkTheme ? Colors.white70 : Colors.black54,
            fontSize: 12,
          ),
        ),
        onTap: null, // Disable tap to prevent random actions
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        tileColor:
            themeProvider.isDarkTheme ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
        contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      ),
    );
  }
}
