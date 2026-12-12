// Connects the app to the Firebase project "Tour Guide" (tour-guide-4dd02).
// Written from the project's settings, the same values `flutterfire configure` makes.
// To add iOS or web later, run `flutterfire configure` and it will replace this file.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'Firebase is set up for Android only. Run `flutterfire configure` to add web.',
      );
    }
    switch (defaultTargetPlatform) {
      // Android has its own app id. iOS uses the Android options as a
      // stand-in so a demo on an iPhone starts instead of throwing at launch;
      // for a real iOS build run `flutterfire configure` to add the iOS app.
      case TargetPlatform.android:
      case TargetPlatform.iOS:
        return android;
      default:
        throw UnsupportedError(
          'Firebase is set up for Android and iOS only. Run `flutterfire configure` to add $defaultTargetPlatform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBQU9zHrNpFNfrD68Kdlz7n80nYdR8MFpg',
    appId: '1:104364759434:android:eb1ad7594e9e5d9d805073',
    messagingSenderId: '104364759434',
    projectId: 'tour-guide-4dd02',
    storageBucket: 'tour-guide-4dd02.firebasestorage.app',
  );
}
