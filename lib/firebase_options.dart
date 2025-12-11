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
    apiKey: 'AIzaSyB92sh-4MriIQwPm718iDNL2bqv3iqe1Ak',
    appId: '1:42451007858:web:ba706d8aeeee723bd105eb',
    messagingSenderId: '42451007858',
    projectId: 'bcs-881fc',
    authDomain: 'bcs-881fc.firebaseapp.com',
    storageBucket: 'bcs-881fc.firebasestorage.app',
    measurementId: 'G-EYE537S6SF',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB92sh-4MriIQwPm718iDNL2bqv3iqe1Ak',
    appId: '1:42451007858:android:YOUR_ANDROID_APP_ID',
    messagingSenderId: '42451007858',
    projectId: 'bcs-881fc',
    storageBucket: 'bcs-881fc.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyB92sh-4MriIQwPm718iDNL2bqv3iqe1Ak',
    appId: '1:42451007858:ios:YOUR_iOS_APP_ID',
    messagingSenderId: '42451007858',
    projectId: 'bcs-881fc',
    storageBucket: 'bcs-881fc.firebasestorage.app',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyB92sh-4MriIQwPm718iDNL2bqv3iqe1Ak',
    appId: '1:42451007858:macos:YOUR_MACOS_APP_ID',
    messagingSenderId: '42451007858',
    projectId: 'bcs-881fc',
    storageBucket: 'bcs-881fc.firebasestorage.app',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyB92sh-4MriIQwPm718iDNL2bqv3iqe1Ak',
    appId: '1:42451007858:windows:YOUR_WINDOWS_APP_ID',
    messagingSenderId: '42451007858',
    projectId: 'bcs-881fc',
    storageBucket: 'bcs-881fc.firebasestorage.app',
  );
}
