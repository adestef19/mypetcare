import 'package:flutter/material.dart';
import 'core/app_theme.dart';
import 'screens/auth_screen.dart';
import 'screens/main_shell.dart';

void main() {
  runApp(const MyPetCareApp());
}

class MyPetCareApp extends StatelessWidget {
  const MyPetCareApp({super.key, this.home = const SplashScreen()});

  final Widget home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyPetCare',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: home,
    );
  }
}
