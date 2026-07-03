
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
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
    apiKey: 'AIzaSyBkP_6VPVkbr7Z3oaBXKuR3_Wm6WnXQp3Q',
    appId: '1:581644678857:web:85849734ac175bf36bff18',
    messagingSenderId: '581644678857',
    projectId: 'eproject-1b673',
    authDomain: 'eproject-1b673.firebaseapp.com',
    storageBucket: 'eproject-1b673.firebasestorage.app',
    measurementId: 'G-DBE3MV8DEY',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAHam15Gpt3qo18uWDM_IdvxYnhAF45Wpg',
    appId: '1:581644678857:android:0ebc716f91b7fa826bff18',
    messagingSenderId: '581644678857',
    projectId: 'eproject-1b673',
    storageBucket: 'eproject-1b673.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyA_cudDkFQDWCtpOyvUX1p3ml0V0iyv1NU',
    appId: '1:581644678857:ios:9c34c50ff873f9186bff18',
    messagingSenderId: '581644678857',
    projectId: 'eproject-1b673',
    storageBucket: 'eproject-1b673.firebasestorage.app',
    iosBundleId: 'com.example.eproject',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyA_cudDkFQDWCtpOyvUX1p3ml0V0iyv1NU',
    appId: '1:581644678857:ios:9c34c50ff873f9186bff18',
    messagingSenderId: '581644678857',
    projectId: 'eproject-1b673',
    storageBucket: 'eproject-1b673.firebasestorage.app',
    iosBundleId: 'com.example.eproject',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBkP_6VPVkbr7Z3oaBXKuR3_Wm6WnXQp3Q',
    appId: '1:581644678857:web:85849734ac175bf36bff18',
    messagingSenderId: '581644678857',
    projectId: 'eproject-1b673',
    authDomain: 'eproject-1b673.firebaseapp.com',
    storageBucket: 'eproject-1b673.firebasestorage.app',
    measurementId: 'G-DBE3MV8DEY',
  );

}