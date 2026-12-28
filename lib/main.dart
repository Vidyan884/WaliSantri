import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/app_theme.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    // Fullscreen edge-to-edge: konten mengisi seluruh layar HP
    // (status bar & navigation bar transparan), bukan sebidang
    // area di bawah bar sistem. Ikon bar diatur per-layar lewat
    // AnnotatedRegion di [WaliSantriApp].
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }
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

  /// Stepper pengenalan fitur tampil setelah login pertama dalam satu
  /// sesi aplikasi (sebelum halaman utama). Penyimpanan lintas sesi
  /// menyusul bersama integrasi backend/storage.
  bool _showOnboarding = false;
  bool _sudahLihatOnboarding = false;

  /// Splash & Login berlatar gelap (hijau hutan); halaman terang
  /// (onboarding, halaman utama ber-navbar terang) butuh ikon bar
  /// gelap, mode gelap butuh ikon terang lagi.
  SystemUiOverlayStyle get _overlayStyle {
    final latarGelap =
        _showSplash || (!_showOnboarding && !_isLoggedIn) || _isDarkMode;
    final ikon = latarGelap ? Brightness.light : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
      statusBarIconBrightness: ikon,
      statusBarBrightness: latarGelap ? Brightness.dark : Brightness.light,
      systemNavigationBarIconBrightness: ikon,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WaliSantri',
      debugShowCheckedModeBanner: false,
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: _overlayStyle,
        child: child ?? const SizedBox.shrink(),
      ),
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
          : _showOnboarding
          ? OnboardingScreen(
              onFinish: () => setState(() {
                _showOnboarding = false;
                _sudahLihatOnboarding = true;
                _isLoggedIn = true;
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
              onLogin: () => setState(() {
                if (_sudahLihatOnboarding) {
                  _isLoggedIn = true;
                } else {
                  _showOnboarding = true;
                }
              }),
              fromSplash: _loginFromSplash,
            ),
    );
  }
}
