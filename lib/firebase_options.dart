import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBUNMqfjB2HpMgNbY0u0ZUTBROvGQDRnHo',
    appId: '1:837891412154:android:062ccab81f0a1a9e153283',
    messagingSenderId: '837891412154',
    projectId: 'blood-bridge-8c4d7',
    storageBucket: 'blood-bridge-8c4d7.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyC9P_p56NTBpqpjo-aI2pvC_fEegz2Zai0',
    appId: '1:837891412154:ios:b3d3d6aaeb48c54f153283',
    messagingSenderId: '837891412154',
    projectId: 'blood-bridge-8c4d7',
    storageBucket: 'blood-bridge-8c4d7.firebasestorage.app',
    iosBundleId: 'com.blood.bridge',
  );
}
