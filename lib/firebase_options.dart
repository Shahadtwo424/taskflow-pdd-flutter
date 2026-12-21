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
        return web;
      case TargetPlatform.iOS:
        return web;
      case TargetPlatform.macOS:
        return web;
      case TargetPlatform.windows:
        return web;
      case TargetPlatform.linux:
        return web;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAeMa0E7XjT4FlLBmAnUsQ-IcqIf97fwYg',
    appId: '1:634018833086:web:445f987e5d54364eb374ef',
    messagingSenderId: '634018833086',
    projectId: 'taskflow-pdd',
    authDomain: 'taskflow-pdd.firebaseapp.com',
    storageBucket: 'taskflow-pdd.firebasestorage.app',
    measurementId: 'G-QNRfNMRC69',
  );
}
