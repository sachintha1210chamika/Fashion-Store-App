import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return const FirebaseOptions(
        apiKey: "AIzaSyBrYjWyqX4EPboYX1vc_GAUb9Cf_TO3ezQ",
        authDomain: "sachintha-chamika.firebaseapp.com",
        projectId: "sachintha-chamika",
        storageBucket: "sachintha-chamika.firebasestorage.app",
        messagingSenderId: "129593071929",
        appId: "1:129593071929:web:160da89e7634613ebff0e8",
      );
    }
    // Android සහ iOS සඳහා දැනට හිස්ව තිබුණත් ප්‍රශ්නයක් නැත,
    // මන්ද ඔබ දැනට පාවිච්චි කරන්නේ Web එක නිසා.
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return const FirebaseOptions(
          apiKey: '',
          appId: '',
          messagingSenderId: '',
          projectId: 'sachintha-chamika',
        );
      case TargetPlatform.iOS:
        return const FirebaseOptions(
          apiKey: '',
          appId: '',
          messagingSenderId: '',
          projectId: 'sachintha-chamika',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }
}
