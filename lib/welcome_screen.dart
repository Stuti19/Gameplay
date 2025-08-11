import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'sign_in_screen.dart';
import 'widgets/ThemeAwareBackground.dart';
import 'providers/theme_provider.dart';
import 'controller_navigation_wrapper.dart';

class WelcomeScreen extends StatefulWidget {
  @override
  _WelcomeScreenState createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _isContinueSelected = false;

  void _onContinuePressed() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => SignInScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ControllerNavigationWrapper(
      onNext: _onContinuePressed,
      child: ThemeAwareBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            // Center everything both vertically and horizontally
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center, // vertical center
              crossAxisAlignment: CrossAxisAlignment.center, // horizontal center
              mainAxisSize: MainAxisSize.min,
              children: [
                // Welcome Text
                Text(
                  'Welcome to the SpinBot',
                  style: TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),

                // SizedBox(height: 30),

                // Controller Image
                Image.asset(
                  'assets/controller.png',
                  width: 500,
                  height: 200,
                  fit: BoxFit.contain,
                ),

                // SizedBox(height: 30),

                // Continue Button
                GestureDetector(
                  onTapDown: (_) {
                    setState(() {
                      _isContinueSelected = true;
                    });
                  },
                  onTapUp: (_) {
                    setState(() {
                      _isContinueSelected = false;
                    });
                    _onContinuePressed();
                  },
                  onTapCancel: () {
                    setState(() {
                      _isContinueSelected = false;
                    });
                  },
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: 200),
                    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Colors.white30,
                        width: 2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Continue',
                          style: TextStyle(
                            fontSize: 20,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 10),
                        Icon(
                          Icons.arrow_forward,
                          color: Colors.white,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ));
  }
}
