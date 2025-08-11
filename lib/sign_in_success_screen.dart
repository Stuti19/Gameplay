import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'controller_selection_screen.dart';
import 'widgets/ThemeAwareBackground.dart';
import 'providers/theme_provider.dart';
import 'controller_navigation_wrapper.dart';

class SignInSuccessScreen extends StatefulWidget {
  final String userName;

  SignInSuccessScreen({required this.userName});

  @override
  _SignInSuccessScreenState createState() => _SignInSuccessScreenState();
}

class _SignInSuccessScreenState extends State<SignInSuccessScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    ));

    _animationController.forward();

    // Auto-navigate after 3 seconds
    Future.delayed(Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ControllerSelectionScreen(),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onContinuePressed() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ControllerSelectionScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final safePadding = MediaQuery.of(context).padding;

    return ControllerNavigationWrapper(
      onNext: _onContinuePressed,
      child: ThemeAwareBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: screenHeight - safePadding.top - safePadding.bottom,
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Success Icon
                      ScaleTransition(
                        scale: _scaleAnimation,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check,
                            size: 60,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(height: 40),

                      // Success Message
                      FadeTransition(
                        opacity: _fadeAnimation,
                        child: Column(
                          children: [
                            Consumer<ThemeProvider>(
                              builder: (context, themeProvider, child) {
                                return Text(
                                  'Welcome!',
                                  style: TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                    color: themeProvider.isDarkTheme ? Colors.white : Colors.black,
                                  ),
                                  textAlign: TextAlign.center,
                                );
                              },
                            ),
                            SizedBox(height: 10),
                            Consumer<ThemeProvider>(
                              builder: (context, themeProvider, child) {
                                return Text(
                                  'Sign in successful',
                                  style: TextStyle(
                                    fontSize: 20,
                                    color: themeProvider.isDarkTheme ? Colors.white70 : Colors.black54,
                                  ),
                                  textAlign: TextAlign.center,
                                );
                              },
                            ),
                            SizedBox(height: 5),
                            Text(
                              widget.userName,
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      // SizedBox(height: 60),

                      // Continue Button
                      FadeTransition(
                        opacity: _fadeAnimation,
                        child: GestureDetector(
                          onTap: _onContinuePressed,
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal:40, vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white30, width: 2),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Consumer<ThemeProvider>(
                                  builder: (context, themeProvider, child) {
                                    return Text(
                                      'Continue',
                                      style: TextStyle(
                                        fontSize: 17,
                                        // fontWeight: FontWeight.bold,
                                        color: themeProvider.isDarkTheme ? Colors.white : Colors.black,
                                      ),
                                    );
                                  },
                                ),
                                SizedBox(width: 10),
                                Consumer<ThemeProvider>(
                                  builder: (context, themeProvider, child) {
                                    return Icon(
                                      Icons.arrow_forward,
                                      color: themeProvider.isDarkTheme ? Colors.white : Colors.black,
                                      size: 20,
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // SizedBox(height: 40),

                      // Auto-navigate message
                      FadeTransition(
                        opacity: _fadeAnimation,
                        child: Consumer<ThemeProvider>(
                          builder: (context, themeProvider, child) {
                            return Text(
                              'Continuing automatically in 3 seconds...',
                              style: TextStyle(
                                color: themeProvider.isDarkTheme ? Colors.white60 : Colors.black54,
                                fontSize: 14,
                              ),
                              textAlign: TextAlign.center,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ));
  }
}
