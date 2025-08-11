import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'sign_in_success_screen.dart';
import 'controller_navigation.dart';
import 'widgets/ThemeAwareBackground.dart';
import 'providers/theme_provider.dart';
import 'controller_navigation_wrapper.dart';

class SignInScreen extends StatefulWidget {
  @override
  _SignInScreenState createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  bool _isSigningIn = false;
  bool _isSignInButtonSelected = false;

  Future<void> _signInWithGoogle() async {
    if (_isSigningIn) return; // Prevent multiple sign-in attempts
    
    setState(() {
      _isSigningIn = true;
    });
    
    try {
      // Check if already signed in
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        // Already signed in, just navigate to success screen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => SignInSuccessScreen(
              userName: currentUser.displayName ?? 'User',
            ),
          ),
        );
        return;
      }
      
      // Check if Firebase is initialized
      if (Firebase.apps.isEmpty) {
        throw Exception('Firebase not initialized');
      }

      // Initialize Google Sign In
      final GoogleSignIn googleSignIn = GoogleSignIn();
      
      // Clear any cached sign-in
      await googleSignIn.signOut();
      
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      
      if (googleUser == null) {
        // User cancelled the sign-in
        setState(() {
          _isSigningIn = false;
        });
        return;
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      if (googleAuth.accessToken == null || googleAuth.idToken == null) {
        throw Exception('Failed to get authentication tokens');
      }

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the credential
      final UserCredential userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      
      // Check if sign-in was successful
      if (userCredential.user != null) {
        // Navigate to success screen with user name
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => SignInSuccessScreen(
                userName: userCredential.user!.displayName ?? 'User',
              ),
            ),
          );
        }
      } else {
        throw Exception('Sign-in failed: No user returned');
      }
    } catch (e) {
      print('Google Sign-In Error: $e');
      if (mounted) {
        String errorMessage = 'Sign in failed';
        
        if (e.toString().contains('network') || e.toString().contains('NetworkError')) {
          errorMessage = 'Network error. Check your connection.';
        } else if (e.toString().contains('Firebase not initialized')) {
          errorMessage = 'App not configured properly.';
        } else if (e.toString().contains('sign_in_canceled') || e.toString().contains('cancelled')) {
          errorMessage = 'Sign in was cancelled.';
        } else if (e.toString().contains('account-exists-with-different-credential')) {
          errorMessage = 'Account exists with different sign-in method.';
        } else if (e.toString().contains('DEVELOPER_ERROR') || e.toString().contains('10')) {
          errorMessage = 'SHA-1 fingerprint mismatch. Check Firebase config.';
        } else if (e.toString().contains('PigeonUserDetails')) {
          // Known issue with Google Sign In - check if user is actually signed in
          await Future.delayed(Duration(milliseconds: 1000)); // Wait longer for auth state to update
          final user = FirebaseAuth.instance.currentUser;
          if (user != null) {
            if (mounted) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => SignInSuccessScreen(
                    userName: user.displayName ?? 'User',
                  ),
                ),
              );
            }
            return;
          }
          // Try to sign in silently as a fallback
          try {
            final GoogleSignIn googleSignIn = GoogleSignIn();
            final GoogleSignInAccount? account = await googleSignIn.signInSilently();
            if (account != null) {
              final GoogleSignInAuthentication auth = await account.authentication;
              final credential = GoogleAuthProvider.credential(
                accessToken: auth.accessToken,
                idToken: auth.idToken,
              );
              final userCred = await FirebaseAuth.instance.signInWithCredential(credential);
              if (userCred.user != null && mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SignInSuccessScreen(
                      userName: userCred.user!.displayName ?? 'User',
                    ),
                  ),
                );
                return;
              }
            }
          } catch (_) {}
          errorMessage = 'Sign-in completed but UI error occurred.';
        } else {
          errorMessage = 'Error: ${e.toString()}';
        }
        
        Fluttertoast.showToast(
          msg: errorMessage,
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
      setState(() {
        _isSigningIn = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ControllerNavigationWrapper(
      onNext: () {
        if (!_isSigningIn) {
          setState(() {
            _isSignInButtonSelected = true;
          });
          _signInWithGoogle();
          Future.delayed(Duration(milliseconds: 300), () {
            if (mounted) {
              setState(() {
                _isSignInButtonSelected = false;
              });
            }
          });
        }
      },
      child: ThemeAwareBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
              ),
              child: Row(
                children: [
                  // Left side - Controller Image
                  Expanded(
                    child: Center(
                      child: Image.asset(
                        'assets/controller.png',
                        width: 500,
                        height: 300,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  // Right side - Sign in content
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // SpinBot Logo
                          Image.asset(
                            'assets/spinbot_logo.png',
                            width: 100,
                            height: 100,
                            fit: BoxFit.contain,
                          ),
                          SizedBox(height: 20),
                          // Welcome text
                          Consumer<ThemeProvider>(
                            builder: (context, themeProvider, child) {
                              return Text(
                                'Welcome to the SpinBot',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: themeProvider.isDarkTheme ? Colors.white : Colors.black,
                                ),
                                textAlign: TextAlign.center,
                              );
                            },
                          ),
                          SizedBox(height: 30),
                          // Sign In Button
                          GestureDetector(
                            onTap: _isSigningIn ? null : _signInWithGoogle,
                            child: AnimatedContainer(
                              duration: Duration(milliseconds: 200),
                              padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                              decoration: BoxDecoration(
                                color: _isSignInButtonSelected 
                                    ? Colors.blue 
                                    : Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                                border: _isSignInButtonSelected 
                                    ? Border.all(color: Colors.blue, width: 2)
                                    : Border.all(color: Colors.white30, width: 1),
                              ),
                              child: _isSigningIn
                                  ? Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor: AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 10),
                                        Consumer<ThemeProvider>(
                                          builder: (context, themeProvider, child) {
                                            return Text(
                                              'Signing in...',
                                              style: TextStyle(
                                                fontSize: 16,
                                                color: themeProvider.isDarkTheme ? Colors.white : Colors.black,
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    )
                                  : Consumer<ThemeProvider>(
                                      builder: (context, themeProvider, child) {
                                        return Text(
                                          'Sign in with Google',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: themeProvider.isDarkTheme ? Colors.white : Colors.black,
                                          ),
                                        );
                                      },
                                    ),
                            ),
                          ),
                          SizedBox(height: 20),
                          // Terms text
                          Consumer<ThemeProvider>(
                            builder: (context, themeProvider, child) {
                              return Text(
                                'By logging in, you agree to our terms and conditions',
                                style: TextStyle(
                                  color: themeProvider.isDarkTheme ? Colors.white60 : Colors.black54,
                                  fontSize: 12,
                                ),
                                textAlign: TextAlign.center,
                              );
                            },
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
      ),
    ));
  }
}