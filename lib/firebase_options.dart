import 'package:firebase_core/firebase_core.dart';

/// Lightweight fallback used when the FlutterFire CLI-generated
/// `firebase_options.dart` is not present. This allows the app to
/// initialize Firebase without platform-specific options during
/// development or CI. Replace with the generated file for full
/// Firebase functionality.
class DefaultFirebaseOptions {
  static FirebaseOptions? get currentPlatform => null;
}
