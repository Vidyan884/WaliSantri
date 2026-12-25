import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../widgets/common_widgets.dart';

/// Halaman login wali santri — meniru contoh di `assets/images/contohlogin.jpg`
/// (hero di atas, logo lingkaran + nama aplikasi di tengah yang menimpa
/// batas hero, form bergaris bawah, dan tombol LOGIN pill hijau gelap),
/// disesuaikan ke WaliSantri: logo Al-Amien, nama WaliSantri, dan token
/// warna aplikasi.
///
/// Isiannya bukan e-mail: **nama wali** dan **NIS santri yang terdaftar**
/// sebagai kata sandi (tetap tersamarkan seperti password). Halaman ini
/// muncul setelah splash screen selesai. **Tidak ada pendaftaran** —
/// hanya login. Belum terhubung ke backend: tombol LOGIN cukup
/// memvalidasi kedua isian tidak kosong (contoh), lalu memanggil
/// [onLogin] untuk masuk ke halaman utama.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.onLogin});

  /// Dipanggil setelah isian valid — masuk ke halaman utama.
  final VoidCallback onLogin;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _namaWaliController = TextEditingController();
  final TextEditingController _kataSandiController = TextEditingController();
  bool _sandiTerlihat = false;
  String? _namaError;
  String? _kataSandiError;

  @override
  void dispose() {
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

  InputDecoration _dekorasiGarisBawah({String? hint, String? errorText}) {
    final scheme = Theme.of(context).colorScheme;
    return InputDecoration(
      hintText: hint,
      errorText: errorText,
      filled: false,
      contentPadding: const EdgeInsets.symmetric(vertical: 10),
      enabledBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      focusedBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: AppColors.emerald, width: 1.5),
      ),
      errorBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: scheme.error),
      ),
      focusedErrorBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: scheme.error, width: 1.5),
      ),
      hintStyle: TextStyle(color: mutedTextColor(context)),
    );
  }

  Widget _labelField(String label) {
    return Text(
      label,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: mutedTextColor(context),
        fontWeight: FontWeight.w600,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;

    // Layar pendek: hero dan jarak diringkas agar tombol LOGIN tetap
    // terlihat tanpa scroll di HP kecil.
    final compact = MediaQuery.sizeOf(context).height < 760;
    final heroHeight = compact ? 158.0 : 230.0;

    return Scaffold(
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              // Hero gradien hijau di atas (pengganti area foto pada
              // contoh), dengan logo yang menimpa batas bawahnya.
              Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(32),
                      bottomRight: Radius.circular(32),
                    ),
                    child: Container(
                      height: heroHeight,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        gradient: AppColors.gradientSantri,
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            top: -70,
                            right: -30,
                            child: Container(
                              width: 200,
                              height: 270,
                              decoration: BoxDecoration(
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(120),
                                  topRight: Radius.circular(120),
                                ),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.14),
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: -60,
                            left: -30,
                            child: Container(
                              width: 140,
                              height: 140,
                              decoration: BoxDecoration(
                                color: AppColors.limeAccent.withValues(
                                  alpha: 0.12,
                                ),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 56,
                            right: 40,
                            child: Container(
                              width: 9,
                              height: 9,
                              decoration: BoxDecoration(
                                color: AppColors.limeAccent.withValues(
                                  alpha: 0.55,
                                ),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Logo Al-Amien menimpa batas hero & latar (seperti
                  // logo lingkaran pada contoh).
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: -52,
                    child: Center(
                      child: Container(
                        width: 104,
                        height: 104,
                        decoration: BoxDecoration(
                          color: scheme.surface,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: scheme.outlineVariant),
                          boxShadow: AppShadows.hero(),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(27),
                          child: Image.asset(
                            'assets/images/logo-al-amien.webp',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: compact ? 60 : 68),
              // Nama aplikasi + subjudul (pengganti wordmark pada contoh).
              Text(
                'WaliSantri',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: isDark ? Colors.white : AppColors.forest,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Aplikasi Orang Tua / Wali Santri',
                textAlign: TextAlign.center,
                style: TextStyle(color: mutedTextColor(context)),
              ),
              SizedBox(height: compact ? 24 : 36),
              // Form login — tanpa tab daftar/mendaftar.
              Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Selamat datang kembali',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Masuk untuk melihat tagihan dan perkembangan '
                          'santri Anda.',
                          style: TextStyle(color: mutedTextColor(context)),
                        ),
                        SizedBox(height: compact ? 20 : 28),
                        _labelField('Nama Wali'),
                        TextField(
                          controller: _namaWaliController,
                          keyboardType: TextInputType.text,
                          textInputAction: TextInputAction.next,
                          decoration: _dekorasiGarisBawah(
                            hint: 'Nama wali santri',
                            errorText: _namaError,
                          ),
                          onChanged: (_) {
                            if (_namaError != null) {
                              setState(() => _namaError = null);
                            }
                          },
                        ),
                        SizedBox(height: compact ? 14 : 20),
                        _labelField('Kata Sandi (NIS Santri)'),
                        TextField(
                          controller: _kataSandiController,
                          obscureText: !_sandiTerlihat,
                          textInputAction: TextInputAction.done,
                          decoration:
                              _dekorasiGarisBawah(
                                hint: '••••••••',
                                errorText: _kataSandiError,
                              ).copyWith(
                                suffixIcon: IconButton(
                                  tooltip: _sandiTerlihat
                                      ? 'Sembunyikan NIS'
                                      : 'Tampilkan NIS',
                                  icon: Icon(
                                    _sandiTerlihat
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    color: mutedTextColor(context),
                                  ),
                                  onPressed: () => setState(
                                    () => _sandiTerlihat = !_sandiTerlihat,
                                  ),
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
                          alignment: Alignment.centerLeft,
                          child: TextButton(
                            onPressed: _lupaNis,
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 8,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text(
                              'Lupa NIS?',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _masuk,
                          style: FilledButton.styleFrom(
                            backgroundColor: isDark
                                ? AppColors.emerald
                                : AppColors.forest,
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(54),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                            ),
                          ),
                          child: const Text('LOGIN'),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Masukkan nama wali dan NIS santri yang '
                          'terdaftar di pondok. Akun dibuat oleh pihak '
                          'pondok — tidak ada pendaftaran di aplikasi ini.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: mutedTextColor(context),
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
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
