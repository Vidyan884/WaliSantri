import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../app/app_theme.dart';
import '../widgets/common_widgets.dart';

/// Stepper onboarding yang tampil setelah login, sebelum halaman
/// utama — pengenalan singkat fitur WaliSantri dalam empat langkah
/// yang bisa digeser (PageView) atau dilewati dengan tombol
/// "Lewati" / "Lanjut", diakhiri tombol "Mulai Sekarang".
/// Visualnya memakai aset existing aplikasi: karakter santri
/// putra/putri (`assets/images/characters/`) di setiap langkah,
/// dipadukan ikon existing (akademik, jadwal, kehadiran, bayar,
/// bank, lonceng notifikasi) dan hero masjid pada langkah pertama.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onFinish});

  /// Selesai onboarding (Lewati atau langkah terakhir) — masuk
  /// ke halaman utama.
  final VoidCallback onFinish;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _index = 0;

  static const _steps = <({String eyebrow, String title, String body})>[
    (
      eyebrow: 'SELAMAT DATANG',
      title: 'Pantau perkembangan santri dari mana saja',
      body:
          'Lihat dashboard, ringkasan kehadiran, dan pengumuman '
          'pondok dalam satu aplikasi.',
    ),
    (
      eyebrow: 'DATA AKADEMIK',
      title: 'Akademik & kehadiran selalu terupdate',
      body:
          'Jadwal harian, kehadiran per mata pelajaran, dan profil '
          'santri digital dalam genggaman.',
    ),
    (
      eyebrow: 'PEMBAYARAN',
      title: 'Bayar tagihan tanpa antre',
      body:
          'Pilih tagihan Akademik atau Dapur, lalu bayar via '
          'Bank Al-Amien atau tunai di bendahara pondok.',
    ),
    (
      eyebrow: 'NOTIFIKASI',
      title: 'Tidak ketinggalan info penting',
      body:
          'Pengingat jatuh tempo, pembayaran diterima, dan '
          'pengumuman pondok langsung ke ponsel Anda.',
    ),
  ];

  bool get _isLast => _index == _steps.length - 1;

  bool _precached = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precached) return;
    _precached = true;
    // Decode ilustrasi hero/karakter lebih awal agar langkah
    // pertama tidak berkedip kosong saat stepper pertama tampil.
    for (final path in const [
      'assets/images/backgrounds/hero_background_masjid.png',
      'assets/images/characters/santri_putra.png',
      'assets/images/characters/santri_putri.png',
    ]) {
      precacheImage(AssetImage(path), context);
    }
  }

  void _goTo(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  void _next() {
    if (_isLast) {
      widget.onFinish();
    } else {
      _goTo(_index + 1);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Widget _visualFor(int index) {
    final radius = BorderRadius.circular(28);
    switch (index) {
      case 0:
        return LayoutBuilder(
          builder: (context, constraints) {
            // Tinggi karakter mengikuti lebar visual agar kedua
            // karakter selalu muat (tidak meluber di layar sempit).
            final charH = ((constraints.maxWidth - 28) / 2.12).clamp(
              80.0,
              168.0,
            );
            return ClipRRect(
              borderRadius: radius,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/backgrounds/hero_background_masjid.png',
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                  ),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 28),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Image.asset(
                            'assets/images/characters/santri_putra.png',
                            height: charH,
                            fit: BoxFit.contain,
                          ),
                          Transform.translate(
                            offset: const Offset(-20, 0),
                            child: Image.asset(
                              'assets/images/characters/santri_putri.png',
                              height: charH,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      case 1:
        // Akademik: karakter putra + ikon existing (akademik, jadwal,
        // kehadiran), diskalakan mengikuti lebar visual.
        return LayoutBuilder(
          builder: (context, constraints) {
            final s = ((constraints.maxWidth - 16) / 284).clamp(0.6, 1.0);
            return Container(
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: radius,
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/characters/santri_putra.png',
                    height: 150 * s,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 16),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(
                        'assets/images/icons/akademik.svg',
                        width: 96 * s,
                        height: 96 * s,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgPicture.asset(
                            'assets/images/icons/icon_schedule.svg',
                            width: 56 * s,
                            height: 56 * s,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(width: 8),
                          SvgPicture.asset(
                            'assets/images/icons/kehadiran.svg',
                            width: 56 * s,
                            height: 56 * s,
                            fit: BoxFit.contain,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      case 2:
        // Pembayaran: karakter putri + ikon existing (bayar, bank),
        // diskalakan mengikuti lebar visual.
        return LayoutBuilder(
          builder: (context, constraints) {
            final s = ((constraints.maxWidth - 16) / 260).clamp(0.6, 1.0);
            return Container(
              decoration: BoxDecoration(
                color: AppColors.warningBg,
                borderRadius: radius,
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/characters/santri_putri.png',
                    height: 150 * s,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 16),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(
                        'assets/images/icons/bayar.svg',
                        width: 96 * s,
                        height: 96 * s,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 8),
                      SvgPicture.asset(
                        'assets/images/icons/bank.svg',
                        width: 64 * s,
                        height: 64 * s,
                        fit: BoxFit.contain,
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      default:
        // Notifikasi: kedua karakter di sudut bawah, lonceng di tengah.
        return Container(
          decoration: BoxDecoration(
            color: AppColors.softLime,
            borderRadius: radius,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Align(
                alignment: Alignment.bottomLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: Image.asset(
                    'assets/images/characters/santri_putra.png',
                    height: 118,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Image.asset(
                    'assets/images/characters/santri_putri.png',
                    height: 118,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              Center(
                child: SvgPicture.asset(
                  'assets/images/icons/notifications/notification_bell.svg',
                  width: 148,
                  height: 148,
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
        );
    }
  }

  Widget _buildPage(int index) {
    final step = _steps[index];
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Isi langkah bisa di-scroll vertikal di layar pendek (PageView
    // horizontal tetap menangani geser antar-langkah), sehingga
    // tidak pernah meluber di height berapa pun.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Tinggi visual mengikuti tinggi layar aktual
                  // (fullscreen di layar tinggi), bukan tinggi tetap
                  // ukuran HP; di layar pendek tetap bisa di-scroll.
                  SizedBox(
                    height: ((constraints.maxHeight - 28) * 0.36).clamp(
                      180.0,
                      360.0,
                    ),
                    child: _visualFor(index),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    step.eyebrow,
                    style: TextStyle(
                      color: isDark
                          ? AppColors.successLight
                          : AppColors.emerald,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.6,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    step.title,
                    style: TextStyle(
                      color: isDark ? Colors.white : AppColors.primaryText,
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    step.body,
                    style: TextStyle(
                      color: mutedTextColor(context),
                      fontSize: 14.5,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
              child: Row(
                children: [
                  if (_index > 0)
                    IconButton(
                      tooltip: 'Kembali',
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => _goTo(_index - 1),
                    )
                  else
                    const SizedBox(width: 48),
                  const Spacer(),
                  if (!_isLast)
                    TextButton(
                      onPressed: widget.onFinish,
                      child: const Text('Lewati'),
                    )
                  else
                    const SizedBox(width: 48),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Row(
                    children: [
                      for (var i = 0; i < _steps.length; i++) ...[
                        Expanded(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOutCubic,
                            height: 4,
                            decoration: BoxDecoration(
                              color: i <= _index
                                  ? AppColors.emerald
                                  : Theme.of(
                                      context,
                                    ).colorScheme.outlineVariant,
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                            ),
                          ),
                        ),
                        if (i != _steps.length - 1) const SizedBox(width: 6),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _index = index),
                children: [
                  for (var i = 0; i < _steps.length; i++) _buildPage(i),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                8,
                24,
                20 + MediaQuery.paddingOf(context).bottom,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: PrimaryButton(
                    label: _isLast ? 'Mulai Sekarang' : 'Lanjut',
                    icon: _isLast ? Icons.check : Icons.arrow_forward,
                    onPressed: _next,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
