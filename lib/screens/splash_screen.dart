import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../widgets/splash_background_painter.dart';

/// Splash screen dengan komposisi geometris referensi (virtual canvas
/// 300×550): bentuk geometris & medali terbentuk, sparkle muncul bergantian,
/// logo resmi Al-Amien muncul (fade + scale), wordmark "WaliSantri.",
/// "AL-AMIEN", tagline, dan progress indicator di bagian bawah — seluruhnya
/// dalam durasi existing. Setelah animasi selesai foreground memudar
/// (background tetap) lalu [onFinished] dipanggil. Ketuk untuk melewati.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const _logoAsset = 'assets/images/logo-al-amien.webp';

  late final AnimationController _controller;

  /// Controller fase shared-element (logo + wordmark bergerak ke posisi
  /// header Login). Dimulai dari animasi selesai/tap-to-skip; pada
  /// progress [SplashLoginMotion.swapAt] halaman diserahkan ke Login,
  /// yang melanjutkan gerakan dari progress yang sama.
  late final AnimationController _phase2;
  bool _phase2Started = false;
  Timer? _timer;
  bool _selesai = false;

  // Background: bentuk geometris terbentuk halus, sparkle muncul staggered.
  late final Animation<double> _shapesReveal;
  late final List<Animation<double>> _sparkleAnims;

  // Logo resmi: fade + scale 0.85 → 1.
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoScale;

  // Wordmark WaliSantri.: fade + slide-up halus.
  late final Animation<double> _titleOpacity;
  late final Animation<double> _titleRise;

  // AL-AMIEN, tagline, lalu progress bar (durasi keseluruhan tetap).
  late final Animation<double> _subtitleOpacity;
  late final Animation<double> _taglineOpacity;
  late final Animation<double> _taglineRise;
  late final Animation<double> _progress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2300),
    );

    // Urutan: bentuk terbentuk → sparkle staggered → logo → wordmark →
    // AL-AMIEN → tagline → progress. Semua interval relatif terhadap
    // durasi controller existing (2300ms) — tidak ada waktu tunggu baru.
    _shapesReveal = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.02, 0.40, curve: Curves.easeInOutCubic),
      ),
    );
    _sparkleAnims = [
      for (final start in const [0.16, 0.24, 0.32, 0.40, 0.48, 0.56])
        Tween<double>(begin: 0, end: 1).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Interval(start, start + 0.16, curve: Curves.easeOutCubic),
          ),
        ),
    ];

    _logoOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.30, 0.62, curve: Curves.easeOutCubic),
      ),
    );
    _logoScale = Tween<double>(begin: 0.85, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.30, 0.62, curve: Curves.easeOutCubic),
      ),
    );

    _titleOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.52, 0.72, curve: Curves.easeOutCubic),
      ),
    );
    _titleRise = Tween<double>(begin: 12, end: 0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.52, 0.72, curve: Curves.easeOutCubic),
      ),
    );

    _subtitleOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.62, 0.80, curve: Curves.easeOutCubic),
      ),
    );
    _taglineOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.70, 0.88, curve: Curves.easeOutCubic),
      ),
    );
    _taglineRise = Tween<double>(begin: 12, end: 0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.70, 0.88, curve: Curves.easeOutCubic),
      ),
    );
    _progress = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.58, 1.0, curve: Curves.easeInOut),
      ),
    );

    _phase2 =
        AnimationController(
          vsync: this,
          duration: SplashLoginMotion.movementDuration,
        )..addListener(() {
          // Serahkan ke Login tepat pada titik handover gerakan bersama.
          if (!_selesai && _phase2.value >= SplashLoginMotion.swapAt) {
            _selesai = true;
            widget.onFinished();
          }
        });

    _controller.forward();

    // Setelah rangkaian animasi selesai: fase gerakan bersama dimulai.
    _timer = Timer(const Duration(milliseconds: 2350), _mulaiSelesai);
  }

  void _mulaiSelesai() {
    if (!mounted || _selesai || _phase2Started) return;
    // Reduced motion: langsung serahkan ke Login tanpa gerakan/fade.
    if (MediaQuery.disableAnimationsOf(context)) {
      _selesai = true;
      widget.onFinished();
      return;
    }
    setState(() => _phase2Started = true);
    // Entrance dianggap selesai (penting untuk tap-to-skip): logo &
    // wordmark berada pada posisi akhir splash, lalu bergerak bersama.
    _controller.value = 1;
    _phase2.forward(from: 0);
  }

  /// Fase twinkle halus: satu pulsa lembut setelah seluruh sparkle muncul
  /// (interval akhir controller), kembali ke keadaan akhir di fase 1.
  /// Sengaja diturunkan dari controller existing agar tidak ada animasi
  /// tak-henti yang menghalangi `pumpAndSettle` dan tidak bocor ticker.
  double _twinklePhase(double controllerValue) {
    if (controllerValue <= 0.74) return 0;
    return ((controllerValue - 0.74) / 0.26).clamp(0.0, 1.0);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _phase2.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Hormati reduced motion: semua animasi reveal langsung ke keadaan akhir.
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    double v(Animation<double> animation) => reduceMotion ? 1 : animation.value;

    return GestureDetector(
      onTap: _mulaiSelesai,
      child: Scaffold(
        backgroundColor: AppColors.primaryForest,
        body: Stack(
          children: [
            // Background geometris bersama Login Screen. Bidang utama
            // langsung tampil; bentuk geometris & sparkle tereveal oleh controller
            // yang sama. Background tidak ikut fade-out agar transisi ke
            // Login seamless dalam satu kanvas yang sama.
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => Positioned.fill(
                child: IslamicEmeraldBackground(
                  shapesReveal: reduceMotion ? 1 : _shapesReveal.value,
                  sparkleValues: reduceMotion
                      ? const [1, 1, 1, 1, 1, 1]
                      : [for (final a in _sparkleAnims) a.value],
                  twinklePhase: reduceMotion
                      ? 0
                      : _twinklePhase(_controller.value),
                ),
              ),
            ),
            // Foreground: logo & wordmark bergerak bersama ke header Login
            // tanpa fade; AL-AMIEN/tagline/progress fade-out. Posisi dari
            // transformasi yang sama dengan painter (virtual 300×550).
            AnimatedBuilder(
              animation: Listenable.merge([_controller, _phase2]),
              builder: (context, _) => LayoutBuilder(
                builder: (context, constraints) {
                  final w = constraints.maxWidth;
                  final h = constraints.maxHeight;
                  final s = SplashLoginMotion.scaleFor(Size(w, h));
                  final dy = (h - 550 * s) / 2;
                  final cx = w / 2;

                  // Interpolasi shared-element (222→74, 82→53.3, dst.).
                  final moveP = _phase2Started
                      ? SplashLoginMotion.curved(_phase2.value)
                      : 0.0;
                  final fade = _phase2Started
                      ? SplashLoginMotion.fadeOutFactor(_phase2.value)
                      : 1.0;
                  final logoCurSize = lerpDouble(82, 53.3, moveP)! * s;
                  final logoCenterY = dy + lerpDouble(222, 74, moveP)! * s;
                  final titleFontVirtual = lerpDouble(34, 26, moveP)!;
                  final titleBaseline = lerpDouble(303, 132, moveP)!;

                  // Y pada spesifikasi adalah baseline teks; konversi ke top
                  // widget dengan ascent tipografi (±0.82 em).
                  double topForBaseline(double baseline, double fontSize) =>
                      dy + baseline * s - fontSize * s * 0.82;

                  // Progress: ±89% tinggi viewport (Y490 pada canvas
                  // referensi), dibatasi SafeArea bawah.
                  final safeBottom = MediaQuery.paddingOf(context).bottom;
                  final progressTop = math
                      .min(h * 0.89, h - safeBottom - 16)
                      .clamp(0.0, h);

                  return Stack(
                    children: [
                      // Logo resmi Al-Amien: pusat (150, 222), 82×82.
                      Positioned(
                        left: cx - logoCurSize / 2,
                        top: logoCenterY - logoCurSize / 2,
                        width: logoCurSize,
                        height: logoCurSize,
                        child: AnimatedBuilder(
                          animation: _controller,
                          builder: (context, child) => Opacity(
                            opacity: v(_logoOpacity).clamp(0, 1),
                            child: Transform.scale(
                              scale: reduceMotion ? 1 : _logoScale.value,
                              child: child,
                            ),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                logoCurSize * 0.22,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.28),
                                  blurRadius: 28 * s,
                                  spreadRadius: -6 * s,
                                  offset: Offset(0, 10 * s),
                                ),
                              ],
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.14),
                                width: 1,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(
                                logoCurSize * 0.22 - 1,
                              ),
                              child: Image.asset(
                                _logoAsset,
                                width: logoCurSize,
                                height: logoCurSize,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Wordmark WaliSantri. — baseline Y303, 34sp.
                      Positioned(
                        left: 0,
                        right: 0,
                        top: topForBaseline(titleBaseline, titleFontVirtual),
                        child: AnimatedBuilder(
                          animation: _controller,
                          builder: (context, _) => Opacity(
                            opacity: v(_titleOpacity).clamp(0, 1),
                            child: Transform.translate(
                              offset: Offset(
                                0,
                                reduceMotion ? 0 : _titleRise.value,
                              ),
                              child: Text.rich(
                                const TextSpan(
                                  children: [
                                    TextSpan(text: 'WaliSantri'),
                                    TextSpan(
                                      text: '.',
                                      style: TextStyle(
                                        color: AppColors.limeAccent,
                                      ),
                                    ),
                                  ],
                                ),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: titleFontVirtual * s,
                                  height: 1.0,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing:
                                      lerpDouble(-1.6, -1.4, moveP)! * s,
                                  color: AppColors.ivory,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      // AL-AMIEN — baseline Y326, 10sp, letter spacing 4.
                      Positioned(
                        left: 0,
                        right: 0,
                        top: topForBaseline(326, 10),
                        child: AnimatedBuilder(
                          animation: _controller,
                          builder: (context, _) => Opacity(
                            opacity: (v(_subtitleOpacity) * fade).clamp(0, 1),
                            child: Text(
                              'AL-AMIEN',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 10 * s,
                                height: 1.0,
                                letterSpacing: 4 * s,
                                fontWeight: FontWeight.w500,
                                color: AppColors.softSage,
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Tagline — baseline Y369, 10sp (negative space cukup).
                      Positioned(
                        left: 0,
                        right: 0,
                        top: topForBaseline(369, 10),
                        child: AnimatedBuilder(
                          animation: _controller,
                          builder: (context, _) => Opacity(
                            opacity: (v(_taglineOpacity) * fade).clamp(0, 1),
                            child: Transform.translate(
                              offset: Offset(
                                0,
                                reduceMotion ? 0 : _taglineRise.value,
                              ),
                              child: Text(
                                'Lebih dekat dengan buah hati.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 10 * s,
                                  height: 1.0,
                                  color: AppColors.softSage,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Progress indicator — virtual X125 Y490 W50 H3 (±89%).
                      Positioned(
                        left: cx - 25 * s,
                        top: progressTop,
                        width: 50 * s,
                        height: 3 * s,
                        child: AnimatedBuilder(
                          animation: _controller,
                          builder: (context, _) => Opacity(
                            opacity: (v(_subtitleOpacity) * fade).clamp(0, 1),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(1.5 * s),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(1.5 * s),
                                child: Stack(
                                  children: [
                                    Container(
                                      color: Colors.white.withValues(
                                        alpha: 0.13,
                                      ),
                                    ),
                                    FractionallySizedBox(
                                      widthFactor: reduceMotion
                                          ? 1
                                          : _progress.value.clamp(0, 1),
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
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
