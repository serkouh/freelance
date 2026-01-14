
import 'package:flutter/material.dart';
import 'package:mojanah/screens/splash_screen.dart';
import 'package:mojanah/theme/app_colors.dart';

void main() {
  FlutterError.onError = (FlutterErrorDetails details) {
    // Handle Flutter framework errors
    print('Flutter Error: ${details.exception}');
    // Optionally, log the error or report to a service like Firebase Crashlytics
  };
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mo Jannah',

      theme: ThemeData(
        useMaterial3: false,
        primarySwatch: Colors.green,
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: AppColors.primaryGreenDark,
          selectionColor: Color.fromARGB(255, 153, 228, 199),
          selectionHandleColor: AppColors.primaryGreenDark,
        ),
      ),
      home: const SplashScreen(), // Set your initial home page here
    );
  }
}
