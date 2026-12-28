import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app/app_theme.dart';
import '../widgets/app_toast.dart';
import '../widgets/splash_background_painter.dart';

/// Halaman login wali santri — desain kartu di atas latar emerald.
///
/// Komposisi baru (sebelumnya poster raster penuh layar + form
/// fixed tanpa kartu): branding menempel di zona emerald
/// [IslamicEmeraldBackground] yang sama dengan Splash, lalu form
/// berada di dalam satu kartu terang (radius 28, shadow lembut)
/// dengan label field yang jelas, tombol "Masuk" selebar layar,
/// dan tombol sidik jari sebagai aksi sekunder. Kartu berada di
/// dalam scroll view sehingga halaman tetap muat dan bisa
/// dijangkau di layar pendek (320px) maupun saat keyboard terbuka;
/// di layar lebar kartu dibatasi 420px di tengah.
///
/// Logo & wordmark adalah lanjutan shared-element dari Splash
/// (posisi akhir [_branding] identik dengan endpoint Splash —
/// jangan diubah tanpa mengubah SplashScreen juga). Konten lain
/// fade + slide-up di akhir gerakan itu ([_reveal]).
///
/// Isiannya bukan e-mail: **nama wali** dan **NIS santri yang
/// terdaftar** sebagai kata sandi (tetap tersamarkan seperti
/// password). **Tidak ada pendaftaran** — hanya login. Belum
/// terhubung ke backend: tombol cukup memvalidasi kedua isian
/// tidak kosong (contoh), lalu memanggil [onLogin].
///
/// Alur sidik jari: kredensial login manual pertama kali disimpan
/// di perangkat (NIS sebagai hash contoh); kunjungan berikutnya
/// tombol sidik jari langsung masuk tanpa mengisi form lagi.
/// Sebelum ada kredensial tersimpan, sidik jari hanya menampilkan
/// arahan mengisi form terlebih dahulu (tidak langsung login).
/// Verifikasi sidik jarinya masih simulasi — sensor asli
/// (`local_auth`) menyusul saat integrasi produksi.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.onLogin,
    this.fromSplash = false,
  });

  /// Dipanggil setelah isian valid — masuk ke halaman utama.
  final VoidCallback onLogin;

  /// True bila halaman ini muncul dari Splash: logo & wordmark
  /// melanjutkan gerakan bersama dari Splash. False (mis. setelah
  /// logout) berarti tampil statis pada posisi akhir.
  final bool fromSplash;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final TextEditingController _namaWaliController = TextEditingController();
  final TextEditingController _kataSandiController = TextEditingController();
  bool _sandiTerlihat = false;
  bool _namaFokus = false;
  bool _sandiFokus = false;
  String? _namaError;
  String? _kataSandiError;

  final FocusNode _namaFocusNode = FocusNode();
  final FocusNode _sandiFocusNode = FocusNode();

  /// Controller lanjutan gerakan bersama logo + wordmark dari Splash.
  late final AnimationController _shared;

  // Kunci penyimpanan sesi lokal di perangkat (contoh — verifikasi
  // produksi tetap di backend saat integrasi).
  static const _kunciSesiTersimpan = 'sesi_tersimpan';
  static const _kunciNamaWali = 'nama_wali_tersimpan';
  static const _kunciHashNis = 'hash_nis_tersimpan';

  /// Sudah pernah login manual (nama wali + NIS) dan kredensialnya
  /// tersimpan di perangkat ini?
  bool _sesiTersimpan = false;
  bool _memuatSesi = true;
  bool _memverifikasi = false;

  @override
  void initState() {
    super.initState();
    // Border field mengikuti field yang sedang fokus.
    _namaFocusNode.addListener(() {
      if (mounted) setState(() => _namaFokus = _namaFocusNode.hasFocus);
    });
    _sandiFocusNode.addListener(() {
      if (mounted) setState(() => _sandiFokus = _sandiFocusNode.hasFocus);
    });
    _shared = AnimationController(
      vsync: this,
      duration: SplashLoginMotion.movementDuration,
    );
    if (widget.fromSplash) {
      _shared.forward(from: SplashLoginMotion.swapAt);
    } else {
      _shared.value = 1;
    }
    _muatSesi();
  }

  @override
  void dispose() {
    _shared.dispose();
    _namaFocusNode.dispose();
    _sandiFocusNode.dispose();
    _namaWaliController.dispose();
    _kataSandiController.dispose();
    super.dispose();
  }

  /// Muat status sesi tersimpan dari penyimpanan lokal perangkat.
  Future<void> _muatSesi() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _sesiTersimpan = prefs.getBool(_kunciSesiTersimpan) ?? false;
        _memuatSesi = false;
      });
    } catch (_) {
      // Platform tanpa penyimpanan (mis. test): anggap belum tersimpan.
      if (mounted) setState(() => _memuatSesi = false);
    }
  }

  /// Hash NIS untuk disimpan (contoh djb2 — NIS asli tidak disimpan
  /// plaintext). Verifikasi yang aman terjadi di backend pada
  /// integrasi produksi; hash lokal ini hanya penanda sesi contoh.
  static String _hashNis(String nis) {
    var h = 5381;
    for (final unit in nis.codeUnits) {
      h = ((h * 33) + unit) & 0x7fffffff;
    }
    return h.toString();
  }

  /// Simpan kredensial manual yang berhasil dipakai login, agar
  /// kunjungan berikutnya bisa langsung login dengan sidik jari.
  Future<void> _simpanSesi(String nama, String nis) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kunciSesiTersimpan, true);
      await prefs.setString(_kunciNamaWali, nama);
      await prefs.setString(_kunciHashNis, _hashNis(nis));
    } catch (_) {
      // Gagal menyimpan tidak menghalangi login manual ini.
    }
    if (mounted) setState(() => _sesiTersimpan = true);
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
      // Simpan kredensial di background (tidak memblokir masuk);
      // setelah tersimpan, kunjungan berikutnya cukup sidik jari.
      unawaited(_simpanSesi(nama, nis));
      widget.onLogin();
    }
  }

  /// Login sidik jari: hanya bila kredensial sudah pernah tersimpan
  /// dari login manual sebelumnya. Belum tersimpan → arahkan isi
  /// nama wali + NIS dulu (tidak langsung login).
  Future<void> _sidikJari() async {
    if (_memverifikasi) return;
    if (!_sesiTersimpan) {
      AppToast.warning(
        context,
        title: 'Sidik jari belum aktif',
        message:
            'Masukkan nama wali dan NIS Anda dulu, lalu tap Masuk '
            'untuk menyimpan kredensial. Setelah tersimpan, Anda '
            'bisa langsung login dengan sidik jari.',
        duration: const Duration(seconds: 6),
      );
      return;
    }
    setState(() => _memverifikasi = true);
    // Simulasi verifikasi biometrik (contoh): ganti dengan
    // local_auth `authenticate()` saat sensor asli diintegrasikan.
    // Alur sesi tersimpan di atas sudah jalan apa adanya.
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => _memverifikasi = false);
    widget.onLogin();
  }

  void _lupaNis() {
    AppToast.info(
      context,
      title: 'Lupa NIS?',
      message:
          'Bila lupa NIS santri Anda, hubungi kantor pondok. '
          '(Belum terhubung ke backend — contoh.)',
    );
  }

  void _hubungiPondok() {
    AppToast.info(
      context,
      title: 'Bantuan login',
      message:
          'Hubungi kantor pondok bila membutuhkan bantuan login. '
          '(Belum terhubung ke backend — contoh.)',
    );
  }

  /// Reveal konten Login (bukan branding): fade + slide-up halus
  /// mulai pada fraksi [start] dari progress gerakan bersama,
  /// overlap di akhir.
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

  /// Branding header: logo & wordmark pada kotak final yang
  /// ter-reserve, digerakkan dengan translate + interpolasi ukuran
  /// dari posisi Splash. Pada progress 1 posisinya persis posisi
  /// akhir Splash (tanpa lompatan). Posisi akhir ini adalah kontrak
  /// dengan SplashScreen — jangan diubah sendiri.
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
      // Body tidak di-resize oleh keyboard: posisi branding dihitung
      // dari tinggi layar penuh agar shared-element dari Splash tidak
      // bergeser. Keyboard diatasi lewat padding bawah scroll view
      // (viewInsets) di bawah, bukan resize body.
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColors.primaryForest,
      body: Stack(
        children: [
          // Background geometris yang sama dengan Splash — bukan
          // poster raster lagi, jadi latar selalu tajam di segala
          // rasio layar dan transisi dari Splash mulus.
          const Positioned.fill(child: IslamicEmeraldBackground()),
          // Tap di area latar (selain field/tombol/kartu) menutup
          // keyboard.
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => FocusScope.of(context).unfocus(),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final h = constraints.maxHeight;
              final s = SplashLoginMotion.scaleFor(Size(w, h));
              final dy = (h - 550 * s) / 2;
              // Jarak atas agar pusat logo final tepat di Y74 virtual
              // (endpoint shared-element Splash).
              final topSpacer = (dy + (74 - 53.3 / 2) * s - 24).clamp(
                0.0,
                double.infinity,
              );
              final keyboardBottom = MediaQuery.viewInsetsOf(context).bottom;
              final bottomInset = MediaQuery.paddingOf(context).bottom;

              return Column(
                children: [
                  // 1) Branding di zona emerald atas.
                  Padding(
                    padding: EdgeInsets.fromLTRB(24, 24, 24, 0),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(height: topSpacer),
                            _branding(s),
                            SizedBox(height: 8 * s),
                            _reveal(
                              start: 0.62,
                              child: Text(
                                'Aplikasi Orang Tua / Wali Santri',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: (10.5 * s).clamp(10.0, 14.0),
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
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // 2) Kartu form: satu-satunya bagian yang scroll.
                  // Padding bawah mengikuti keyboard agar field &
                  // tombol tetap bisa dijangkau saat keyboard terbuka
                  // tanpa menggeser branding.
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        4,
                        20,
                        24 + bottomInset + keyboardBottom,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _reveal(start: 0.70, child: _formCard()),
                              const SizedBox(height: 8),
                              _reveal(
                                start: 0.82,
                                child: TextButton(
                                  onPressed: _hubungiPondok,
                                  style: TextButton.styleFrom(
                                    minimumSize: const Size(64, 44),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.call_outlined,
                                        size: 17,
                                        color: AppColors.softSage,
                                      ),
                                      SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          'Butuh bantuan? Hubungi pondok',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: AppColors.softSage,
                                            fontWeight: FontWeight.w600,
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
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  /// Label kecil di atas field. [trailing] dipakai untuk tautan
  /// "Lupa NIS?" sejajar label NIS.
  Widget _fieldLabel(String label, {Widget? trailing}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.successLight : AppColors.primaryText,
              ),
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  /// Dekorasi field terisi standar aplikasi: border mengikuti
  /// state error > fokus (emerald) > netral. Controller, validasi,
  /// dan perilaku input tidak berubah — hanya tampilannya.
  InputDecoration _dekorasiField({
    required String hint,
    required IconData icon,
    required bool focused,
    String? errorText,
    String? helperText,
    Widget? suffixIcon,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = errorText != null
        ? scheme.error
        : focused
        ? AppColors.emerald
        : scheme.outlineVariant;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(
        color: borderColor,
        width: (errorText != null || focused) ? 1.5 : 1,
      ),
    );
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: scheme.onSurfaceVariant.withValues(alpha: 0.75),
        fontSize: 14.5,
      ),
      filled: true,
      fillColor: scheme.surfaceContainerHighest,
      border: border,
      enabledBorder: border,
      focusedBorder: border,
      errorBorder: border,
      focusedErrorBorder: border,
      errorText: errorText,
      errorStyle: TextStyle(fontSize: 12, color: scheme.error),
      helperText: errorText == null ? helperText : null,
      helperStyle: TextStyle(
        fontSize: 12,
        color: scheme.onSurfaceVariant.withValues(alpha: 0.85),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      prefixIcon: Icon(
        icon,
        size: 20,
        color: isDark
            ? AppColors.successLight.withValues(alpha: 0.85)
            : AppColors.forest.withValues(alpha: 0.65),
      ),
      suffixIcon: suffixIcon,
    );
  }

  /// Kartu form: sambutan + dua field berlabel + "Lupa NIS?" +
  /// tombol Masuk selebar layar + pemisah + sidik jari. Logika
  /// isian/validasi dan penanganannya tidak berubah.
  Widget _formCard() {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fieldTextStyle = TextStyle(fontSize: 15, color: scheme.onSurface);
    final narrow = MediaQuery.sizeOf(context).width < 360;
    final cardPadding = narrow ? 20.0 : 24.0;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: scheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepGreen.withValues(alpha: isDark ? 0.45 : 0.20),
            blurRadius: 32,
            spreadRadius: -12,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(cardPadding, 22, cardPadding, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Sambutan
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.emerald.withValues(alpha: 0.18)
                    : AppColors.softSage,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.mosque_outlined,
                    size: 14,
                    color: isDark ? AppColors.successLight : AppColors.forest,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Pondok Pesantren Al-Amien',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.successLight
                            : AppColors.forest,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Masuk ke Akun',
            style: TextStyle(
              fontSize: 24,
              height: 1.2,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Selamat datang kembali! Masuk untuk melihat tagihan, '
            'informasi akademik, dan perkembangan santri Anda.',
            style: TextStyle(
              fontSize: 13.5,
              height: 1.45,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 22),

          // Nama wali
          _fieldLabel('Nama Wali Santri'),
          TextField(
            controller: _namaWaliController,
            focusNode: _namaFocusNode,
            keyboardType: TextInputType.name,
            textInputAction: TextInputAction.next,
            style: fieldTextStyle,
            decoration: _dekorasiField(
              hint: 'Nama wali santri',
              icon: Icons.person_outline,
              focused: _namaFokus,
              errorText: _namaError,
            ),
            onChanged: (_) {
              if (_namaError != null) {
                setState(() => _namaError = null);
              }
            },
          ),
          const SizedBox(height: 18),

          // NIS santri (kata sandi)
          _fieldLabel(
            'NIS Santri',
            trailing: TextButton(
              onPressed: _lupaNis,
              style: TextButton.styleFrom(
                foregroundColor: isDark
                    ? AppColors.successLight
                    : AppColors.forest,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(64, 32),
                tapTargetSize: MaterialTapTargetSize.padded,
                textStyle: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text(
                'Lupa NIS?',
                style: TextStyle(decoration: TextDecoration.underline),
              ),
            ),
          ),
          TextField(
            controller: _kataSandiController,
            focusNode: _sandiFocusNode,
            textInputAction: TextInputAction.done,
            obscureText: !_sandiTerlihat,
            autocorrect: false,
            enableSuggestions: false,
            style: fieldTextStyle,
            decoration: _dekorasiField(
              hint: 'NIS santri Anda',
              icon: Icons.lock_outline,
              focused: _sandiFokus,
              errorText: _kataSandiError,
              helperText: 'NIS santri yang terdaftar di pondok.',
              suffixIcon: IconButton(
                tooltip: _sandiTerlihat ? 'Sembunyikan NIS' : 'Tampilkan NIS',
                icon: Icon(
                  _sandiTerlihat
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: scheme.onSurfaceVariant,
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
          const SizedBox(height: 20),

          // CTA utama selebar kartu
          FilledButton(
            onPressed: _masuk,
            style: FilledButton.styleFrom(
              backgroundColor: isDark ? AppColors.emerald : AppColors.deepGreen,
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: const Size.fromHeight(54),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              textStyle: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Masuk'),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward, size: 18, color: Colors.white),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Pemisah
          Row(
            children: [
              Expanded(child: Divider(color: scheme.outlineVariant)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'atau',
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              Expanded(child: Divider(color: scheme.outlineVariant)),
            ],
          ),
          const SizedBox(height: 14),

          // Sidik jari sebagai alternatif sekunder
          OutlinedButton(
            onPressed: _memverifikasi ? null : _sidikJari,
            style: OutlinedButton.styleFrom(
              foregroundColor: isDark
                  ? AppColors.successLight
                  : AppColors.forest,
              side: BorderSide(color: scheme.outlineVariant),
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              textStyle: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_memverifikasi)
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: isDark ? AppColors.successLight : AppColors.forest,
                    ),
                  )
                else
                  Icon(
                    Icons.fingerprint,
                    size: 22,
                    color: isDark ? AppColors.successLight : AppColors.forest,
                  ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    _memverifikasi
                        ? 'Memverifikasi sidik jari…'
                        : 'Masuk dengan Sidik Jari',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          if (_sesiTersimpan && !_memuatSesi) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  size: 16,
                  color: AppColors.emerald,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Kredensial tersimpan — Anda bisa langsung masuk '
                    'dengan sidik jari.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
