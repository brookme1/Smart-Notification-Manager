import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'constants/constants.dart';
import 'screens/screens.dart';

/// Main application widget
class SmartNotificationApp extends StatelessWidget {
  const SmartNotificationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Notification Manager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: FutureBuilder(
        future: Firebase.initializeApp(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const SplashScreen();
          }
          if (snapshot.connectionState == ConnectionState.done) {
            return const SplashScreen();
          }
          return const SplashScreen();
        },
      ),
    );
  }
}
