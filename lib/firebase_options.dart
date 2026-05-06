// File generated manually with your exact Firebase project details!
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // Note: Web is using the same credentials as Android for testing on Chrome.
  // For production, you should create a dedicated Web app in Firebase Console.
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyA0HEcM3PIGTOpp5J9BmvNnrw4jnwzcbio',
    appId: '1:118432331126:android:a0bf883f904b3855543657',
    messagingSenderId: '118432331126',
    projectId: 'pitchbook-46d17',
    authDomain: 'pitchbook-46d17.firebaseapp.com',
    storageBucket: 'pitchbook-46d17.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA0HEcM3PIGTOpp5J9BmvNnrw4jnwzcbio',
    appId: '1:118432331126:android:a0bf883f904b3855543657',
    messagingSenderId: '118432331126',
    projectId: 'pitchbook-46d17',
    storageBucket: 'pitchbook-46d17.firebasestorage.app',
  );
}