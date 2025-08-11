import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'home_screen.dart';
import 'controller_navigation.dart';
import 'widgets/ThemeAwareBackground.dart';
import 'providers/theme_provider.dart';
import 'providers/controller_provider.dart';
import 'controller_navigation_wrapper.dart';

class ControllerSelectionScreen extends StatefulWidget {
  @override
  _ControllerSelectionScreenState createState() => _ControllerSelectionScreenState();
}

class _ControllerSelectionScreenState extends State<ControllerSelectionScreen> {
  int _selectedIndex = 0; // 0 for SpinBot, 1 for Other

  void _onControllerSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });

    // Update global controller state
    String controller = index == 0 ? 'spinbot' : 'other';
    Provider.of<ControllerProvider>(context, listen: false).setController(controller);

    // Show selection feedback
    String controllerName = index == 0 ? 'SpinBot Controller' : 'Other Controller';
    Fluttertoast.showToast(
      msg: 'Selected: $controllerName',
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.black87,
      textColor: Colors.white,
    );

    // Navigate to home screen
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => HomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ControllerNavigationWrapper(
      onNavigate: (dx, dy) {
        // Handle horizontal navigation between controller options
        if (dx != 0) {
          int newIndex = _selectedIndex + dx;
          if (newIndex >= 0 && newIndex <= 1) {
            // We have only 2 options
            setState(() {
              _selectedIndex = newIndex;
            });
          }
        }
      },
      onNext: () => _onControllerSelected(_selectedIndex),
      child: ThemeAwareBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height -
                      MediaQuery.of(context).padding.top -
                      MediaQuery.of(context).padding.bottom,
                ),
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Title
                      Consumer<ThemeProvider>(
                        builder: (context, themeProvider, child) {
                          return Text(
                            'Select Your Controller',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: themeProvider.isDarkTheme ? Colors.white : Colors.black,
                            ),
                          );
                        },
                      ),
                      SizedBox(height: 20),
                      // Controller Options
                      Row(
                        children: [
                          // SpinBot Controller
                          Expanded(
                            child: GestureDetector(
                              onTap: () => _onControllerSelected(0),
                              child: Consumer<ThemeProvider>(
                                builder: (context, themeProvider, child) {
                                  bool isSelected = _selectedIndex == 0;
                                  return AnimatedContainer(
                                    duration: Duration(milliseconds: 300),
                                    margin: EdgeInsets.all(10),
                                    padding: EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? (themeProvider.isDarkTheme
                                              ? Colors.white.withOpacity(0.2)
                                              : Colors.black.withOpacity(0.1))
                                          : Colors.white.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: isSelected
                                            ? (themeProvider.isDarkTheme
                                                ? Colors.white
                                                : Colors.black)
                                            : Colors.white30,
                                        width: isSelected ? 3 : 2,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        AnimatedScale(
                                          scale: isSelected ? 1.0 : 0.85,
                                          duration: Duration(milliseconds: 300),
                                          curve: Curves.easeInOut,
                                          child: Image.asset(
                                            'assets/controller.png',
                                            width: 150,
                                            height: 150,
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                        SizedBox(height: 10),
                                        Text(
                                          'SpinBot Controller',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color:
                                                themeProvider.isDarkTheme ? Colors.white : Colors.black,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          // Other Controller
                          Expanded(
                            child: GestureDetector(
                              onTap: () => _onControllerSelected(1),
                              child: Consumer<ThemeProvider>(
                                builder: (context, themeProvider, child) {
                                  bool isSelected = _selectedIndex == 1;
                                  return AnimatedContainer(
                                    duration: Duration(milliseconds: 300),
                                    margin: EdgeInsets.all(10),
                                    padding: EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? (themeProvider.isDarkTheme
                                              ? Colors.white.withOpacity(0.2)
                                              : Colors.black.withOpacity(0.1))
                                          : Colors.white.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: isSelected
                                            ? (themeProvider.isDarkTheme
                                                ? Colors.white
                                                : Colors.black)
                                            : Colors.white30,
                                        width: isSelected ? 3 : 2,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        AnimatedScale(
                                          scale: isSelected ? 1.0 : 0.85,
                                          duration: Duration(milliseconds: 300),
                                          curve: Curves.easeInOut,
                                          child: Image.asset(
                                            'assets/other_controller.png',
                                            width: 120,
                                            height: 120,
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                        SizedBox(height: 40),
                                        Text(
                                          'Other Controller',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: themeProvider.isDarkTheme ? Colors.white : Colors.black,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
