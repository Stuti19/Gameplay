import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyC7LswhHv3PpYF-AYmHrebFCPKMfNigQzs',
    appId: '1:934145638116:web:a1b2c3d4e5f6g7h8i9j0k1',
    messagingSenderId: '934145638116',
    projectId: 'gamepad-9c981',
    authDomain: 'gamepad-9c981.firebaseapp.com',
    storageBucket: 'gamepad-9c981.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC7LswhHv3PpYF-AYmHrebFCPKMfNigQzs',
    appId: '1:934145638116:android:5b313043659e2d25e9b6f1',
    messagingSenderId: '934145638116',
    projectId: 'gamepad-9c981',
    storageBucket: 'gamepad-9c981.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyC7LswhHv3PpYF-AYmHrebFCPKMfNigQzs',
    appId: '1:934145638116:ios:5b313043659e2d25e9b6f1',
    messagingSenderId: '934145638116',
    projectId: 'gamepad-9c981',
    storageBucket: 'gamepad-9c981.firebasestorage.app',
    iosBundleId: 'com.example.gameplay',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyC7LswhHv3PpYF-AYmHrebFCPKMfNigQzs',
    appId: '1:934145638116:macos:5b313043659e2d25e9b6f1',
    messagingSenderId: '934145638116',
    projectId: 'gamepad-9c981',
    storageBucket: 'gamepad-9c981.firebasestorage.app',
    iosBundleId: 'com.example.gameplay',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyC7LswhHv3PpYF-AYmHrebFCPKMfNigQzs',
    appId: '1:934145638116:windows:5b313043659e2d25e9b6f1',
    messagingSenderId: '934145638116',
    projectId: 'gamepad-9c981',
    storageBucket: 'gamepad-9c981.firebasestorage.app',
  );
} 