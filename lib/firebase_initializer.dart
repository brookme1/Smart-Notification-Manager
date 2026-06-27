import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';

/// Firebase initialization helper
class FirebaseInitializer {
  /// Initialize Firebase and return true if successful
  static Future<bool> initialize() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      debugPrint('Firebase initialized successfully');
      return true;
    } catch (e) {
      debugPrint('Failed to initialize Firebase: $e');
      return false;
    }
  }

  /// Check if Firebase is initialized
  static bool get isInitialized {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}
