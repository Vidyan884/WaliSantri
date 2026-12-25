import 'package:flutter/material.dart';

import 'app/app_theme.dart';
import 'screens/main_shell.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const WaliSantriApp());
}

class WaliSantriApp extends StatefulWidget {
  const WaliSantriApp({super.key});

  @override
  State<WaliSantriApp> createState() => _WaliSantriAppState();
}

class _WaliSantriAppState extends State<WaliSantriApp> {
  bool _isDarkMode = false;
  bool _showSplash = true;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WaliSantri',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: _showSplash
          ? SplashScreen(onFinished: () => setState(() => _showSplash = false))
          : MainShell(
              isDarkMode: _isDarkMode,
              onDarkModeChanged: (value) => setState(() => _isDarkMode = value),
            ),
    );
  }
}
