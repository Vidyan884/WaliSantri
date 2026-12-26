import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../widgets/splash_background_painter.dart';

/// Halaman login wali santri di atas background geometris yang sama persis
/// dengan Splash Screen (shared [IslamicEmeraldBackground]).
///
/// Struktur visual empat bagian terpisah:
/// 1. Branding header (logo + wordmark adalah lanjutan shared-element
///    transition dari Splash — bergerak kontinu, bukan fade baru),
/// 2. Welcome section di luar card,
/// 3. Floating glassmorphism card yang hanya membungkus form,
/// 4. Footer di luar card.
///
/// Isiannya bukan e-mail: **nama wali** dan **NIS santri yang terdaftar**
/// sebagai kata sandi (tetap tersamarkan seperti password). **Tidak ada
/// pendaftaran** — hanya login. Belum terhubung ke backend: tombol cukup
/// memvalidasi kedua isian tidak kosong (contoh), lalu memanggil [onLogin].
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.onLogin,
    this.fromSplash = false,
  });

  /// Dipanggil setelah isian valid — masuk ke halaman utama.
  final VoidCallback onLogin;

  /// True bila halaman ini muncul dari Splash: logo & wordmark melanjutkan
  /// gerakan bersama dari Splash (progress [SplashLoginMotion.swapAt] → 1)
  /// dan konten lain fade-in di akhir gerakan. False (mis. setelah logout)
  /// berarti tampil statis pada posisi akhir.
  final bool fromSplash;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final TextEditingController _namaWaliController = TextEditingController();
  final TextEditingController _kataSandiController = TextEditingController();
  bool _sandiTerlihat = false;
  String? _namaError;
  String? _kataSandiError;

  /// Controller lanjutan gerakan bersama logo + wordmark dari Splash.
  late final AnimationController _shared;

  @override
  void initState() {
    super.initState();
    _shared = AnimationController(
      vsync: this,
      duration: SplashLoginMotion.movementDuration,
    );
    if (widget.fromSplash) {
      _shared.forward(from: SplashLoginMotion.swapAt);
    } else {
      _shared.value = 1;
    }
  }

  @override
  void dispose() {
    _shared.dispose();
    _namaWaliController.dispose();
    _kataSandiController.dispose();
    super.dispose();
  }

  void _masuk() {
    final nama = _namaWaliController.text.trim();
    final nis = _kataSandiController.text.trim();

    // Nama wali cukup diisi; kata sandinya adalah NIS santri yang
    // terdaftar, jadi cukup tidak kosong — kecocokannya diverifikasi
    // backend SAS pada tahap integrasi berikutnya.
    final namaError = nama.isEmpty ? 'Masukkan nama wali Anda.' : null;
    final nisError = nis.isEmpty ? 'Masukkan NIS santri Anda.' : null;

    setState(() {
      _namaError = namaError;
      _kataSandiError = nisError;
    });

    if (namaError == null && nisError == null) {
      widget.onLogin();
    }
  }

  void _lupaNis() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Bila lupa NIS santri Anda, hubungi kantor pondok. '
          '(Belum terhubung ke backend — contoh.)',
        ),
      ),
    );
  }

  /// Dekorasi field rounded rectangle untuk kedua isian login.
  /// Controller, validator, dan perilaku input tidak berubah — hanya visual.
  InputDecoration _dekorasiField({
    required String hint,
    required IconData prefixIcon,
    String? errorText,
    Widget? suffixIcon,
  }) {
    final scheme = Theme.of(context).colorScheme;
    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      hintText: hint,
      errorText: errorText,
      errorStyle: TextStyle(fontSize: 12, color: scheme.error),
      filled: true,
      fillColor: AppColors.ivory,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      prefixIcon: Icon(
        prefixIcon,
        size: 20,
        color: AppColors.forest.withValues(alpha: 0.55),
      ),
      prefixIconConstraints: const BoxConstraints(minWidth: 48),
      suffixIcon: suffixIcon,
      hintStyle: TextStyle(
        color: AppColors.secondary.withValues(alpha: 0.8),
        fontSize: 14,
      ),
      enabledBorder: border(AppColors.borderColor),
      focusedBorder: border(AppColors.emerald, 1.5),
      errorBorder: border(scheme.error, 1.2),
      focusedErrorBorder: border(scheme.error, 1.5),
      disabledBorder: border(AppColors.borderColor.withValues(alpha: 0.5)),
    );
  }

  Widget _labelField(String label, double s) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 11 * s,
        height: 1.0,
        fontWeight: FontWeight.w600,
        color: Colors.white,
        shadows: [
          Shadow(
            color: AppColors.deepGreen.withValues(alpha: 0.35),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
    );
  }

  /// Reveal konten Login (bukan branding): fade + slide-up halus mulai
  /// pada fraksi [start] dari progress gerakan bersama, overlap di akhir.
  Widget _reveal({required double start, required Widget child}) {
    if (!widget.fromSplash || MediaQuery.disableAnimationsOf(context)) {
      return child;
    }
    return AnimatedBuilder(
      animation: _shared,
      child: child,
      builder: (context, child) {
        final local = ((_shared.value - start) / (1 - start)).clamp(0.0, 1.0);
        final cv = Curves.easeOutCubic.transform(local);
        return Opacity(
          opacity: cv,
          child: Transform.translate(
            offset: Offset(0, (1 - cv) * 14),
            child: child,
          ),
        );
      },
    );
  }

  /// Branding header: logo & wordmark pada kotak final yang ter-reserve,
  /// digerakkan dengan translate + interpolasi ukuran dari posisi Splash.
  /// Pada progress 1 posisinya persis posisi akhir (tanpa lompatan).
  Widget _branding(double s) {
    Widget buildAt(double rawProgress) {
      final reduce = MediaQuery.disableAnimationsOf(context);
      final p = reduce ? 1.0 : rawProgress;
      final curved = SplashLoginMotion.curved(p);

      final logoCur = ui.lerpDouble(82, 53.3, curved)! * s;
      final logoDy = (ui.lerpDouble(222, 74, curved)! - 74) * s;
      final titleFontV = ui.lerpDouble(34, 26, curved)!;
      final titleDy = (ui.lerpDouble(303, 132, curved)! - 132) * s;
      final titleLs = ui.lerpDouble(-1.6, -1.4, curved)! * s;

      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 53.3 * s,
            height: 53.3 * s,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Transform.translate(
                  offset: Offset(0, logoDy),
                  child: Container(
                    width: logoCur,
                    height: logoCur,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(logoCur * 0.22),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.deepGreen.withValues(alpha: 0.18),
                          blurRadius: 20 * s,
                          spreadRadius: -6 * s,
                          offset: Offset(0, 8 * s),
                        ),
                      ],
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.14),
                        width: 1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(logoCur * 0.22 - 1),
                      child: Image.asset(
                        'assets/images/logo-al-amien.webp',
                        width: logoCur,
                        height: logoCur,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 10 * s),
          SizedBox(
            height: 26 * s,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Transform.translate(
                  offset: Offset(0, titleDy),
                  child: Text.rich(
                    const TextSpan(
                      children: [
                        TextSpan(text: 'WaliSantri'),
                        TextSpan(
                          text: '.',
                          style: TextStyle(color: AppColors.limeAccent),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: titleFontV * s,
                      height: 1.0,
                      fontWeight: FontWeight.w800,
                      letterSpacing: titleLs,
                      color: AppColors.ivory,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (!widget.fromSplash) return buildAt(1);
    return AnimatedBuilder(
      animation: _shared,
      builder: (context, _) => buildAt(_shared.value),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryForest,
      body: Stack(
        children: [
          // Background identik Splash Screen — statis, memenuhi viewport,
          // tidak ikut animasi masuk sehingga tidak ada flash/pergeseran.
          const Positioned.fill(child: IslamicEmeraldBackground()),
          // Tanpa SafeArea agar transform branding identik dengan Splash
          // (endpoint shared-element tidak bergeser saat pergantian halaman);
          // inset bawah ditambahkan pada padding scroll di bawah.
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final h = constraints.maxHeight;
              // Transform yang sama dengan painter & Splash foreground.
              final s = SplashLoginMotion.scaleFor(Size(w, h));
              final dy = (h - 550 * s) / 2;
              final padH = (26 * s).clamp(18.0, 40.0);
              // Jarak atas agar pusat logo final tepat di Y74 virtual.
              final topSpacer = (dy + (74 - 53.3 / 2) * s - 24).clamp(
                0.0,
                double.infinity,
              );

              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  padH,
                  24,
                  padH,
                  24 + MediaQuery.paddingOf(context).bottom,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: topSpacer),
                        // 1) Branding header (di luar card).
                        _branding(s),
                        SizedBox(height: 5 * s),
                        _reveal(
                          start: 0.62,
                          child: Text(
                            'Aplikasi Orang Tua / Wali Santri',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 9.5 * s,
                              height: 1.0,
                              color: AppColors.softSage,
                              shadows: [
                                Shadow(
                                  color: AppColors.deepGreen.withValues(
                                    alpha: 0.35,
                                  ),
                                  blurRadius: 3,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 38 * s),
                        // 2) Welcome section (di luar card, rata kiri).
                        _reveal(
                          start: 0.70,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Selamat datang kembali',
                                style: TextStyle(
                                  fontSize: 21 * s,
                                  height: 1.0,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.5 * s,
                                  color: AppColors.ivory,
                                  shadows: [
                                    Shadow(
                                      color: AppColors.deepGreen.withValues(
                                        alpha: 0.30,
                                      ),
                                      blurRadius: 4,
                                      offset: const Offset(0, 1),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 7 * s),
                              Text(
                                'Masuk untuk melihat tagihan dan '
                                'perkembangan santri Anda.',
                                style: TextStyle(
                                  fontSize: 10.5 * s,
                                  height: 1.5,
                                  color: AppColors.softSage,
                                  shadows: [
                                    Shadow(
                                      color: AppColors.deepGreen.withValues(
                                        alpha: 0.35,
                                      ),
                                      blurRadius: 3,
                                      offset: const Offset(0, 1),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 12 * s),
                        // 3) Floating glassmorphism form card.
                        _reveal(start: 0.78, child: _formCard(s)),
                        SizedBox(height: 24 * s),
                        // 4) Footer (di luar card).
                        _reveal(
                          start: 0.86,
                          child: Text(
                            'Masukkan nama wali dan NIS santri yang '
                            'terdaftar di pondok. Akun dibuat oleh pihak '
                            'pondok — tidak ada pendaftaran di aplikasi ini.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 9.5 * s,
                              height: 1.5,
                              color: AppColors.softSage,
                              shadows: [
                                Shadow(
                                  color: AppColors.deepGreen.withValues(
                                    alpha: 0.35,
                                  ),
                                  blurRadius: 3,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  /// Satu-satunya glassmorphism card: hanya membungkus form autentikasi.
  /// Blur dibatasi `ClipRRect`+`BackdropFilter` pada area card saja;
  /// opacity hanya pada warna latar card, bukan child.
  Widget _formCard(double s) {
    final radius = 21 * s;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 7, sigmaY: 7),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.25),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.deepGreen.withValues(alpha: 0.10),
                blurRadius: 20,
                spreadRadius: -6,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          padding: EdgeInsets.all(17 * s),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _labelField('Nama Wali', s),
              SizedBox(height: 6 * s),
              TextField(
                controller: _namaWaliController,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.next,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.deepGreen,
                ),
                decoration: _dekorasiField(
                  hint: 'Nama wali santri',
                  prefixIcon: Icons.person_outline,
                  errorText: _namaError,
                ),
                onChanged: (_) {
                  if (_namaError != null) {
                    setState(() => _namaError = null);
                  }
                },
              ),
              SizedBox(height: 12 * s),
              _labelField('Kata Sandi (NIS Santri)', s),
              SizedBox(height: 6 * s),
              TextField(
                controller: _kataSandiController,
                obscureText: !_sandiTerlihat,
                textInputAction: TextInputAction.done,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.deepGreen,
                ),
                decoration: _dekorasiField(
                  hint: '••••••••',
                  prefixIcon: Icons.lock_outline,
                  errorText: _kataSandiError,
                  suffixIcon: IconButton(
                    tooltip: _sandiTerlihat
                        ? 'Sembunyikan NIS'
                        : 'Tampilkan NIS',
                    icon: Icon(
                      _sandiTerlihat
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.forest.withValues(alpha: 0.6),
                    ),
                    onPressed: () =>
                        setState(() => _sandiTerlihat = !_sandiTerlihat),
                  ),
                ),
                onChanged: (_) {
                  if (_kataSandiError != null) {
                    setState(() => _kataSandiError = null);
                  }
                },
                onSubmitted: (_) => _masuk(),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _lupaNis,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.ivory,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                    minimumSize: const Size(64, 40),
                    tapTargetSize: MaterialTapTargetSize.padded,
                    textStyle: TextStyle(
                      fontSize: 10.5 * s,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('Lupa NIS?'),
                ),
              ),
              SizedBox(height: 4 * s),
              FilledButton.icon(
                onPressed: _masuk,
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: const Text('Masuk'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.limeAccent,
                  foregroundColor: AppColors.primaryForest,
                  elevation: 2,
                  shadowColor: AppColors.deepGreen.withValues(alpha: 0.18),
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
