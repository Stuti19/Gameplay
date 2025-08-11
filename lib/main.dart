import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'home_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'welcome_screen.dart';
import 'controller_navigation.dart';
import 'controller_overlay.dart';
import 'firebase_options.dart';
import 'providers/theme_provider.dart';
import 'providers/controller_provider.dart';
import 'dart:developer' as developer;
import 'routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Reduce logging verbosity
  developer.log('App starting...', name: 'GamePlay');

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeRight,
    DeviceOrientation.landscapeLeft,
  ]);

  // Optional: Fullscreen immersive mode
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  // Initialize Firebase with options
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    developer.log('Firebase initialized successfully', name: 'GamePlay');
  } catch (e) {
    developer.log('Firebase initialization failed: $e', name: 'GamePlay');
    // Continue without Firebase for now
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ThemeProvider()),
        ChangeNotifierProvider(create: (context) => ControllerProvider()),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'GamePlay',
          debugShowCheckedModeBanner: false,
          theme: themeProvider.isDarkTheme ? ThemeData.dark() : ThemeData.light(),
          home: ControllerOverlayDemo(),
        );
      },
    );
  }
}

class ControllerOverlayDemo extends StatefulWidget {
  @override
  State<ControllerOverlayDemo> createState() => _ControllerOverlayDemoState();
}

class _ControllerOverlayDemoState extends State<ControllerOverlayDemo> {
  bool controllerConnected = true; // Set to true for demo; replace with real logic
  bool settingsPressed = false;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasData) {
              // User is signed in, go directly to home screen
              return HomeScreen();
            }
            // User is not signed in, start with welcome screen
            return WelcomeScreen();
          },
        ),
        ControllerOverlay(
          controllerConnected: controllerConnected,
          settingsPressed: settingsPressed,
        ),
      ],
    );
  }
}
