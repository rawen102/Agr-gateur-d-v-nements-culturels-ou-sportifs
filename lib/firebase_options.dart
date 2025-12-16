// File: lib/firebase_options.dart
import 'package:firebase_core/firebase_core.dart';
/*
Remplacer les valeurs par celles de ton google-services.json :
current_key → apiKey
mobilesdk_app_id → appId
project_id → projectId
storage_bucket → storageBucket
project_number → messagingSenderId*/

 class DefaultFirebaseOptions {
   static const FirebaseOptions currentPlatform = FirebaseOptions(
     apiKey: 'AIzaSyD9sO0fFHey_zOmKRRz5sdV-g-y8-w5IFs',
     appId: '1:982957044758:android:33817222ed574c6dc53137',
     messagingSenderId: '982957044758',
     projectId: 'agregateur-devenements',
  storageBucket: 'agregateur-devenements.firebasestorage.app',
   );
 }