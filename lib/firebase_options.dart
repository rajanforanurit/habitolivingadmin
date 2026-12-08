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
    apiKey: 'AIzaSyAN2eHfAnTaexHxLe8cIm-BSg3COwKN4Qk',
    appId: '1:354471643881:web:849f2d210c671358b67e78',
    messagingSenderId: '354471643881',
    projectId: 'habitolivingadmin',
    authDomain: 'habitolivingadmin.firebaseapp.com',
    storageBucket: 'habitolivingadmin.firebasestorage.app',
    measurementId: 'G-LHV61RHJWS',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDQxdsHYd--Psa5ltL1i3dIFb34Bpr9eZc',
    appId: '1:354471643881:android:1de9d8ed6a2ea842b67e78',
    messagingSenderId: '354471643881',
    projectId: 'habitolivingadmin',
    storageBucket: 'habitolivingadmin.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAcDYy4l1bA2-0Mct26lVNt-00i2vPvt3Y',
    appId: '1:354471643881:ios:e126f7c7395d7a74b67e78',
    messagingSenderId: '354471643881',
    projectId: 'habitolivingadmin',
    storageBucket: 'habitolivingadmin.firebasestorage.app',
    androidClientId: '354471643881-94oln5qfsmvgs4ubhaecctv97tm7hf28.apps.googleusercontent.com',
    iosClientId: '354471643881-217f7dvmn82rlt82e2va8og0aha347ar.apps.googleusercontent.com',
    iosBundleId: 'com.example.habitolivingadmin',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAcDYy4l1bA2-0Mct26lVNt-00i2vPvt3Y',
    appId: '1:354471643881:ios:e126f7c7395d7a74b67e78',
    messagingSenderId: '354471643881',
    projectId: 'habitolivingadmin',
    storageBucket: 'habitolivingadmin.firebasestorage.app',
    androidClientId: '354471643881-94oln5qfsmvgs4ubhaecctv97tm7hf28.apps.googleusercontent.com',
    iosClientId: '354471643881-217f7dvmn82rlt82e2va8og0aha347ar.apps.googleusercontent.com',
    iosBundleId: 'com.example.habitolivingadmin',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyAN2eHfAnTaexHxLe8cIm-BSg3COwKN4Qk',
    appId: '1:354471643881:web:4f67a3a094b11698b67e78',
    messagingSenderId: '354471643881',
    projectId: 'habitolivingadmin',
    authDomain: 'habitolivingadmin.firebaseapp.com',
    storageBucket: 'habitolivingadmin.firebasestorage.app',
    measurementId: 'G-1T00JKZJ2W',
  );
}
