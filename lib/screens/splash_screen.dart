import 'dart:async';

import 'package:flutter/material.dart';

import '../app/app_theme.dart';

/// Splash screen: logo Al-Amien muncul terlebih dahulu (fade + scale),
/// kemudian tulisan "Al-Amien" menyusul dari bawah dengan jarak huruf
/// yang merapat, diikuti garis aksen, subjudul, dan progress bar.
/// Setelah animasi selesai layar memudar lalu [onFinished] dipanggil
/// untuk berpindah ke halaman utama. Ketuk layar untuk melewati.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _logoAsset = 'assets/images/logo-al-amien.webp';

  late final AnimationController _controller;
  Timer? _timer;
  bool _fadeOut = false;
  bool _selesai = false;

  // Logo: muncul dulu, fade + scale + naik pelan.
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoRise;

  // Tulisan Al-Amien: menyusul logo, fade + naik.
  late final Animation<double> _titleOpacity;
  late final Animation<double> _titleRise;

  // Garis aksen lime melebar, subjudul, lalu progress bar.
  late final Animation<double> _lineScale;
  late final Animation<double> _subtitleOpacity;
  late final Animation<double> _progress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2300),
    );

    _logoOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.42, curve: Curves.easeOut),
      ),
    );
    _logoScale = Tween<double>(begin: 0.78, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.48, curve: Curves.easeOutBack),
      ),
    );
    _logoRise = Tween<double>(begin: 22, end: 0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.48, curve: Curves.easeOut),
      ),
    );

    _titleOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.34, 0.66, curve: Curves.easeOut),
      ),
    );
    _titleRise = Tween<double>(begin: 20, end: 0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.34, 0.66, curve: Curves.easeOut),
      ),
    );

    _lineScale = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.52, 0.72, curve: Curves.easeOut),
      ),
    );
    _subtitleOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.60, 0.82, curve: Curves.easeOut),
      ),
    );
    _progress = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.58, 1.0, curve: Curves.easeInOut),
      ),
    );

    _controller.forward();

    // Setelah rangkaian animasi selesai: fade-out, lalu pindah halaman.
    _timer = Timer(const Duration(milliseconds: 2350), _mulaiSelesai);
  }

  void _mulaiSelesai() {
    if (!mounted || _selesai) return;
    setState(() => _fadeOut = true);
    Timer(const Duration(milliseconds: 320), () {
      if (!mounted || _selesai) return;
      _selesai = true;
      widget.onFinished();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _mulaiSelesai,
      child: AnimatedOpacity(
        opacity: _fadeOut ? 0 : 1,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeIn,
        child: Scaffold(
          body: Container(
            decoration: const BoxDecoration(gradient: AppColors.gradientSantri),
            child: Stack(
              children: [
                // Ornamen arch & lingkaran samar di latar
                Positioned(
                  top: -90,
                  right: -40,
                  child: Container(
                    width: 260,
                    height: 340,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(150),
                        topRight: Radius.circular(150),
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.12),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -80,
                  left: -50,
                  child: Container(
                    width: 190,
                    height: 190,
                    decoration: BoxDecoration(
                      color: AppColors.limeAccent.withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 90,
                  right: 36,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppColors.limeAccent.withValues(alpha: 0.5),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 1) Logo muncul terlebih dahulu.
                        AnimatedBuilder(
                          animation: _controller,
                          builder: (context, child) => Opacity(
                            opacity: _logoOpacity.value.clamp(0, 1),
                            child: Transform.translate(
                              offset: Offset(0, _logoRise.value),
                              child: Transform.scale(
                                scale: _logoScale.value,
                                child: child,
                              ),
                            ),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(32),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.35),
                                  blurRadius: 36,
                                  spreadRadius: -8,
                                  offset: const Offset(0, 18),
                                ),
                                BoxShadow(
                                  color: AppColors.limeAccent.withValues(
                                    alpha: 0.22,
                                  ),
                                  blurRadius: 60,
                                  spreadRadius: -12,
                                ),
                              ],
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.18),
                                width: 1.5,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(31),
                              child: Image.asset(
                                _logoAsset,
                                width: 168,
                                height: 168,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                        // 2) Tulisan Al-Amien menyusul di bawah logo.
                        AnimatedBuilder(
                          animation: _controller,
                          builder: (context, _) => Opacity(
                            opacity: _titleOpacity.value.clamp(0, 1),
                            child: Transform.translate(
                              offset: Offset(0, _titleRise.value),
                              child: Text(
                                'Al-Amien',
                                style: TextStyle(
                                  fontSize: 42,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 7 * (1 - _titleOpacity.value),
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        // Garis aksen lime yang melebar.
                        AnimatedBuilder(
                          animation: _controller,
                          builder: (context, _) => Container(
                            width: 56 * _lineScale.value,
                            height: 4,
                            decoration: BoxDecoration(
                              color: AppColors.limeAccent,
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        AnimatedBuilder(
                          animation: _controller,
                          builder: (context, _) => Opacity(
                            opacity: _subtitleOpacity.value.clamp(0, 1),
                            child: const Text(
                              'WALI SANTRI',
                              style: TextStyle(
                                fontSize: 13,
                                letterSpacing: 4,
                                fontWeight: FontWeight.w700,
                                color: Colors.white70,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 44),
                        // Progress bar tipis di bawah teks.
                        AnimatedBuilder(
                          animation: _controller,
                          builder: (context, _) => Opacity(
                            opacity: _subtitleOpacity.value.clamp(0, 1),
                            child: SizedBox(
                              width: 140,
                              height: 4,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.pill,
                                ),
                                child: Stack(
                                  children: [
                                    Container(color: Colors.white24),
                                    FractionallySizedBox(
                                      widthFactor: _progress.value.clamp(0, 1),
                                      child: Container(
                                        color: AppColors.limeAccent,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
