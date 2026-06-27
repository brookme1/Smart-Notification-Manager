import 'package:flutter/material.dart';
import 'app.dart';

/// Application entry point
///
/// This is the starting point of the Smart Notification Manager app.
/// It initializes the Flutter framework and runs the application.
void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Run the application
  runApp(const SmartNotificationApp());
}
