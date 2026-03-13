// Shared Firebase config for AssetFlow Pro (inventory + admin apps).
// Update from: https://console.firebase.google.com/project/paeed-b35ef/settings/general

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return const FirebaseOptions(
        apiKey: 'AIzaSyAwvT3op3cfjJrOc2K5WEgGWMlyIjHIzdU',
        appId: '1:228338593098:web:8c1dd4fb73548a48a025b3',
        messagingSenderId: '228338593098',
        projectId: 'paeed-b35ef',
        authDomain: 'paeed-b35ef.firebaseapp.com',
        storageBucket: 'paeed-b35ef.firebasestorage.app',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'Mobile: use google-services.json / GoogleService-Info.plist.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }
}
