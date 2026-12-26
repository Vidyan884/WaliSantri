import 'package:flutter/material.dart';

import 'app/app_theme.dart';
import 'screens/login_screen.dart';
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

  /// Sudah login? Halaman login tampil setelah splash selesai dan
  /// sebelum halaman utama; logout mengembalikannya ke login.
  bool _isLoggedIn = false;

  /// True hanya saat Login muncul segera setelah Splash (shared-element
  /// transition berlanjut). Logout kembali ke Login statis tanpa animasi itu.
  bool _loginFromSplash = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WaliSantri',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: _showSplash
          ? SplashScreen(
              onFinished: () => setState(() {
                _showSplash = false;
                _loginFromSplash = true;
              }),
            )
          : _isLoggedIn
          ? MainShell(
              isDarkMode: _isDarkMode,
              onDarkModeChanged: (value) => setState(() => _isDarkMode = value),
              onLogout: () => setState(() {
                _isLoggedIn = false;
                _loginFromSplash = false;
              }),
            )
          : LoginScreen(
              onLogin: () => setState(() => _isLoggedIn = true),
              fromSplash: _loginFromSplash,
            ),
    );
  }
}
