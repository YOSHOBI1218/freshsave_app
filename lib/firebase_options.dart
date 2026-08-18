import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

    throw UnsupportedError(
      'DefaultFirebaseOptions have not been configured for this platform.',
    );
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyCVQoy3LFGV5y0ux64Xlt02a2gDymbSb9c",
    authDomain: "food-rescute.firebaseapp.com",
    projectId: "food-rescute",
    storageBucket: "food-rescute.firebasestorage.app",
    messagingSenderId: "469385058810",
    appId: "1:469385058810:web:39b2409316ddcd3bbaac43",
    measurementId: "G-P1VWP72CF5",
  );
}
