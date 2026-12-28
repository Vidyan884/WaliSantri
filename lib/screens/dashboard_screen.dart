import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../app/app_theme.dart';
import '../data/dummy_data.dart';
import '../widgets/common_widgets.dart';

/// Token warna khusus Dashboard (Emerald Soft UI) — lokal file ini agar
/// halaman lain tidak terpengaruh.
abstract final class _DashColors {
  static const deepForest = Color(0xFF043D2D);
  static const forest = Color(0xFF064E3B);
  static const emeraldDark = Color(0xFF047857);
  static const emerald = Color(0xFF059669);
  static const mint = Color(0xFFE5F5EB);
  static const softSage = Color(0xFFDDEBD9);
  static const softAmber = Color(0xFFFFF1D8);
  static const goldenAmber = Color(0xFFE8B04E);
  static const primaryText = Color(0xFF17352B);
  static const secondaryText = Color(0xFF65776D);
  static const border = Color(0xFFE4EBE5);

  // Token card pengumuman utama (Playful Abstract, sesuai SVG pattern).
  static const cream = Color(0xFFF8F1DC);
  static const announcementTitle = Color(0xFF064E3B);
  static const announcementDescription = Color(0xFF586C56);
}

const _heroBgAsset = 'assets/images/backgrounds/hero_background_masjid.png';
const _putraAsset = 'assets/images/characters/santri_putra.png';
const _putriAsset = 'assets/images/characters/santri_putri.png';
const _akademikSvg = 'assets/images/icons/akademik.svg';
const _bayarSvg = 'assets/images/icons/bayar.svg';
const _historySvg = 'assets/images/icons/history.svg';
const _pengaturanSvg = 'assets/images/icons/pengaturan.svg';
const _kehadiranSvg = 'assets/images/icons/kehadiran.svg';
const _nilaiSvg = 'assets/images/icons/nilai.svg';
const _pengumumanSvg = 'assets/images/icons/pengumuman.svg';
const _pengumumanPatternSvg =
    'assets/images/backgrounds/pengumuman_pattern.svg';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.onGoToTab,
    this.isVisible = false,
  });

  /// Pindah ke tab lain di bottom navigation (0=Dashboard, 1=Akademik,
  /// 2=Bayar, 3=History, 4=Pengaturan).
  final ValueChanged<int> onGoToTab;

  /// True saat tab Dashboard sedang tampil — memicu animasi nominal
  /// dan animasi Ringkasan Akademik saat bagiannya terlihat.
  final bool isVisible;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _ringkasanKey = GlobalKey();
  bool _ringkasanTerlihat = false;
  int _ringkasanPlay = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _periksaVisibilitas());
  }

  @override
  void didUpdateWidget(DashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isVisible && !oldWidget.isVisible) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _periksaVisibilitas(),
      );
    } else if (!widget.isVisible && oldWidget.isVisible) {
      // Reset agar animasi berputar ulang saat Dashboard dibuka lagi.
      _ringkasanTerlihat = false;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Animasi Ringkasan Akademik berjalan saat bagiannya masuk viewport
  /// karena scroll (atau sudah terlihat saat Dashboard dibuka).
  /// Keluar viewport mereset flag agar masuk berikutnya memutar ulang.
  void _periksaVisibilitas() {
    if (!mounted) return;
    if (!widget.isVisible) {
      _ringkasanTerlihat = false;
      return;
    }
    final box = _ringkasanKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached) return;
    final topLeft = box.localToGlobal(Offset.zero);
    final screenHeight = MediaQuery.sizeOf(context).height;
    final terlihat =
        topLeft.dy < screenHeight - 60 && topLeft.dy + box.size.height > 0;
    if (terlihat && !_ringkasanTerlihat) {
      _ringkasanTerlihat = true;
      setState(() => _ringkasanPlay++);
    } else if (!terlihat && _ringkasanTerlihat) {
      _ringkasanTerlihat = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final horizontal = width >= AppBreakpoints.tablet ? 28.0 : 20.0;

        // Tagihan terdekat tampil sebagai kartu putih di dalam hero.
        final tagihan = tagihanContoh.isEmpty ? null : tagihanContoh.first;

        return NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => _periksaVisibilitas(),
            );
            return false;
          },
          child: ListView(
            controller: _scrollController,
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              _Entrance(
                child: _HeaderSantri(
                  tagihan: tagihan,
                  isVisible: widget.isVisible,
                  onBayar: () => widget.onGoToTab(2),
                  onLihatProfil: () => widget.onGoToTab(1),
                ),
              ),
              // Kartu menu cepat putih yang menimpa bagian bawah hero.
              Transform.translate(
                offset: const Offset(0, -28),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontal),
                  child: _Entrance(
                    child: _MenuCepat(onGoToTab: widget.onGoToTab),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontal),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Status masuk/tidak hari ini — hal pertama yang
                    // perlu diketahui wali, sebelum identitas santri.
                    _Entrance(
                      child: _KehadiranHariIni(
                        onTap: () => widget.onGoToTab(1),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Identitas santri ringkas (label kartu santri tetap di sini).
                    _Entrance(
                      child: _KartuSantriRingkas(
                        onTap: () => widget.onGoToTab(1),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _DashSectionTitle(
                      svg: _akademikSvg,
                      bg: _DashColors.mint,
                      title: 'Ringkasan akademik',
                    ),
                    const SizedBox(height: 12),
                    _Entrance(
                      child: _RingkasanAkademik(
                        key: _ringkasanKey,
                        playTrigger: _ringkasanPlay,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const _Entrance(child: _Pengumuman()),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Animasi masuk halus: fade + slide-up ringan saat halaman pertama tampil.
class _Entrance extends StatelessWidget {
  const _Entrance({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0, 1),
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 14),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Judul section khusus Dashboard dengan ikon SVG pastel (lokal dashboard,
/// tidak mengubah SectionTitle bersama yang dipakai halaman lain).
class _DashSectionTitle extends StatelessWidget {
  const _DashSectionTitle({
    required this.svg,
    required this.bg,
    required this.title,
  });

  final String svg;
  final Color bg;
  final String title;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          // Bg pastel sudah ada di dalam aset SVG (tile 36dp dari box 44).
          SvgPicture.asset(svg, width: 44, height: 44, fit: BoxFit.contain),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : _DashColors.primaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Hero Dashboard: PNG background masjid memenuhi seluruh hero, sapaan
/// wali di kiri, karakter santri putra/putri di kanan bawah, dan kartu
/// tagihan putih di bagian bawah (data & aksi existing).
class _HeaderSantri extends StatefulWidget {
  const _HeaderSantri({
    required this.tagihan,
    required this.isVisible,
    required this.onBayar,
    required this.onLihatProfil,
  });

  final Tagihan? tagihan;
  final bool isVisible;
  final VoidCallback onBayar;
  final VoidCallback onLihatProfil;

  @override
  State<_HeaderSantri> createState() => _HeaderSantriState();
}

class _HeaderSantriState extends State<_HeaderSantri>
    with SingleTickerProviderStateMixin {
  late final AnimationController _countController;
  late final Animation<double> _countAnim;
  final GlobalKey _greetingKey = GlobalKey();
  double _greetingH = 46;

  @override
  void initState() {
    super.initState();
    _countController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _countAnim = CurvedAnimation(
      parent: _countController,
      curve: const Interval(0.0, 0.8, curve: Curves.easeOut),
    );
    if (widget.isVisible) _countController.forward();
  }

  @override
  void didUpdateWidget(_HeaderSantri oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isVisible && !oldWidget.isVisible) {
      _countController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _countController.dispose();
    super.dispose();
  }

  /// Tinggi sapaan terukur dipakai sebagai spacer di alur Column agar
  /// ilustrasi tidak berubah posisi saat skala teks berubah; sapaan sendiri
  /// digambar sebagai lapisan teratas di atas background hero.
  void _measureGreeting() {
    if (!mounted) return;
    final box = _greetingKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached) return;
    final h = box.size.height;
    if ((h - _greetingH).abs() > 0.5) setState(() => _greetingH = h);
  }

  String get _inisialWali {
    final parts = santriContoh.namaWali
        .replaceAll('.', '')
        .split(' ')
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    return (parts.first[0] + (parts.length > 1 ? parts[1][0] : ''))
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final statusHariIni = _kontenStatusHariIni();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureGreeting());
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(32),
        bottomRight: Radius.circular(32),
      ),
      child: Container(
        // Fallback solid saat PNG dimuat; gambar opaque menutupinya penuh
        // (BoxFit.cover) sehingga tidak ada gradien/sambungan warna.
        decoration: const BoxDecoration(color: _DashColors.forest),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Sapaan digambar sebagai lapisan teratas agar background PNG
            // dapat memenuhi seluruh area hero tanpa menutupi teks; posisi
            // sapaan tidak berubah.
            return Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    _heroBgAsset,
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                  ),
                ),
                // Scrim emerald gelap sangat halus hanya di area sapaan
                // agar teks tetap terbaca di atas langit PNG.
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  child: IgnorePointer(
                    child: Container(
                      height: 14 + _greetingH + 28,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            _DashColors.deepForest.withValues(alpha: 0.28),
                            _DashColors.deepForest.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  // Padding bawah memberi ruang bagi menu cepat yang menimpa hero.
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 44),
                  child: Column(
                    children: [
                      SizedBox(height: _greetingH),
                      const SizedBox(height: 10),
                      _HeroIllustration(
                        heroW: constraints.maxWidth,
                        tagihan: widget.tagihan,
                        countAnim: _countAnim,
                        onBayar: widget.onBayar,
                        onLihatProfil: widget.onLihatProfil,
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 20,
                  top: 14,
                  right: 20,
                  child: Row(
                    key: _greetingKey,
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.35),
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          _inisialWali,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Assalamu\'alaikum,',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                color: Colors.white.withValues(alpha: 0.78),
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              santriContoh.namaWali,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 23,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 7),
                            // Status masuk/tidak hari ini langsung
                            // terlihat di layar pertama; rincian &
                            // tautan detailnya ada di kartu
                            // [_KehadiranHariIni] di bawah hero.
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.pill,
                                ),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    statusHariIni.ikon,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    statusHariIni.pill,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Ilustrasi hero dalam satu Stack: kelompok karakter, lalu kartu
/// tagihan di depan. Background PNG berada di Stack hero [_HeaderSantri].
///
/// Tinggi tumpukan = jarak dari atas stack ke tepi atas kartu + tinggi kartu
/// sebenarnya (kartu adalah anak penentu ukuran stack, dibungkus padding
/// atas). Karakter diposisikan dari atas stack berdasarkan batas visualnya,
/// sehingga batas visual bawah karakter selalu masuk 9dp di belakang tepi
/// atas kartu — karakter terlihat muncul dari belakang kartu tanpa celah,
/// pada lebar dan skala teks berapa pun, tanpa menebak tinggi kartu.
///
/// Batas piksel non-transparan kedua PNG terukur dari alpha aslinya
/// (1261×1247): putra x 0.197–0.765, y 0.025–0.994; putri x 0.224–0.748,
/// y 0.074–0.994. Batas bawah keduanya 0.994 sehingga box yang sejajar atas
/// membuat bagian bawah kedua karakter sejajar. Offset horizontal putri
/// 0.515×lebar box membuat bahu kedua karakter bersentuhan (jarak visual
/// ~0–3dp pada ketinggian bahu y 0.85–0.90).
class _HeroIllustration extends StatelessWidget {
  const _HeroIllustration({
    required this.heroW,
    required this.tagihan,
    required this.countAnim,
    required this.onBayar,
    required this.onLihatProfil,
  });

  final double heroW;
  final Tagihan? tagihan;
  final Animation<double> countAnim;
  final VoidCallback onBayar;
  final VoidCallback onLihatProfil;

  /// Aspek asli PNG karakter (1261×1247) — box digambar pas tanpa distorsi.
  static const _aspect = 1261 / 1247;

  /// Geser horizontal putri terhadap box putra (fraksi lebar box).
  static const _putriDx = 0.515;

  @override
  Widget build(BuildContext context) {
    // Karakter diperbesar ~20% dari implementasi sebelumnya; tinggi hero
    // tidak dibesarkan melebihi kebutuhan ilustrasi (headroom dihitung dari
    // tinggi visual kelompok karakter).
    final charH = (heroW * 0.505).clamp(150.0, 220.0);
    final boxW = charH * _aspect;
    final groupBoxW = boxW * (1 + _putriDx);
    final visR = (_putriDx + 0.748) * boxW;
    final groupH = (0.994 - 0.025) * charH;
    // Ruang di atas kepala karakter dari atas stack ilustrasi.
    final headroom = groupH * 0.23;

    return LayoutBuilder(
      builder: (context, constraints) {
        final stackW = constraints.maxWidth;
        const insetRight = 10.0;
        final groupLeft = stackW - insetRight - visR;
        // Batas visual bawah karakter (dari atas stack) dan tepi atas kartu:
        // selisih keduanya adalah overlap karakter di belakang kartu.
        final charsTop = headroom - 0.025 * charH;
        final cardTop = charsTop + 0.994 * charH - 9.0;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: groupLeft,
              top: charsTop,
              child: SizedBox(
                width: groupBoxW,
                height: charH,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 0,
                      top: 0,
                      child: Image.asset(
                        _putraAsset,
                        width: boxW,
                        height: charH,
                        fit: BoxFit.contain,
                      ),
                    ),
                    Positioned(
                      left: boxW * _putriDx,
                      top: 0,
                      child: Image.asset(
                        _putriAsset,
                        width: boxW,
                        height: charH,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Anak penentu tinggi stack: padding atas menaruh tepi atas
            // kartu tepat 9dp di atas batas visual bawah karakter.
            Padding(
              padding: EdgeInsets.only(top: cardTop),
              child: tagihan != null
                  ? _TagihanCard(
                      tagihan: tagihan!,
                      nominalText: null,
                      countAnim: countAnim,
                      onBayar: onBayar,
                    )
                  : Align(
                      alignment: Alignment.centerLeft,
                      heightFactor: 1,
                      child: _ProfilSantriHero(onLihatProfil: onLihatProfil),
                    ),
            ),
          ],
        );
      },
    );
  }
}

/// Blok profil santri saat tidak ada tagihan terdekat (konten existing).
class _ProfilSantriHero extends StatelessWidget {
  const _ProfilSantriHero({required this.onLihatProfil});

  final VoidCallback onLihatProfil;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          santriContoh.nama,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            height: 1.15,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'NIS ${santriContoh.nis} • Kelas ${santriContoh.kelas} • ${santriContoh.tahunAjaran}',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.82),
            fontSize: 12.5,
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: onLihatProfil,
          icon: const Icon(Icons.arrow_forward, size: 16),
          label: const Text('Lihat Profil'),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.limeAccent,
            foregroundColor: AppColors.deepGreen,
            minimumSize: const Size(0, 42),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
            textStyle: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

/// Kartu tagihan terdekat putih di dalam hero — seluruh data & aksi existing.
class _TagihanCard extends StatelessWidget {
  const _TagihanCard({
    required this.tagihan,
    required this.nominalText,
    required this.countAnim,
    required this.onBayar,
  });

  final Tagihan tagihan;

  /// Teks nominal statis (tidak dipakai; nominal selalu dari countAnim).
  final String? nominalText;
  final Animation<double> countAnim;
  final VoidCallback onBayar;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.cardDark : Colors.white;
    final titleColor = isDark ? Colors.white : _DashColors.primaryText;
    final muted = isDark
        ? Colors.white.withValues(alpha: 0.65)
        : _DashColors.secondaryText;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Kartu sempit: label status & tombol menumpuk vertikal agar tidak
        // overflow (nominal/label panjang tetap terbaca).
        final narrow = constraints.maxWidth < 285;

        final pill = Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: _DashColors.softAmber,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: _DashColors.goldenAmber,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  'Belum dibayar',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.warningText,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        );

        final labelStyle = TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: muted,
        );

        final nominal = AnimatedBuilder(
          animation: countAnim,
          builder: (context, _) => Text(
            formatRupiah((tagihan.nominal * countAnim.value).round()),
            maxLines: 1,
            style: TextStyle(
              color: isDark ? Colors.white : _DashColors.deepForest,
              fontSize: 26,
              height: 1.1,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
        );

        final texts = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${tagihan.label} • ${tagihan.kategori.label}',
              style: TextStyle(
                color: titleColor,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Jatuh tempo ${tagihan.jatuhTempo}',
              style: TextStyle(color: muted, fontSize: 11.5),
            ),
          ],
        );

        final buttonStyle = FilledButton.styleFrom(
          backgroundColor: AppColors.limeAccent,
          foregroundColor: AppColors.deepGreen,
          minimumSize: const Size(0, 38),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
        );
        final button = narrow
            ? FilledButton(
                onPressed: onBayar,
                style: buttonStyle,
                child: const Text('Pilih Cara Bayar'),
              )
            : FilledButton.icon(
                onPressed: onBayar,
                icon: const Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 16,
                ),
                label: const Text('Pilih Cara Bayar'),
                style: buttonStyle,
              );

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.10)
                  : _DashColors.border,
            ),
            boxShadow: [
              BoxShadow(
                color: _DashColors.deepForest.withValues(alpha: 0.16),
                blurRadius: 20,
                spreadRadius: -6,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Bg pastel sudah ada di dalam aset SVG (tile ±44dp).
                  SvgPicture.asset(
                    _bayarSvg,
                    width: 54,
                    height: 54,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (narrow) ...[
                          Text(
                            'Tagihan Terdekat',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: labelStyle,
                          ),
                          const SizedBox(height: 4),
                          pill,
                        ] else
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Tagihan Terdekat',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: labelStyle,
                                ),
                              ),
                              pill,
                            ],
                          ),
                        const SizedBox(height: 2),
                        nominal,
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (narrow) ...[
                texts,
                const SizedBox(height: 8),
                Align(alignment: Alignment.centerRight, child: button),
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(child: texts),
                    const SizedBox(width: 8),
                    button,
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Kartu identitas santri: avatar diisi crop kepala-bahu karakter putra
/// (ilustrasi dekoratif generik — model data tidak memiliki field gender).
class _KartuSantriRingkas extends StatelessWidget {
  const _KartuSantriRingkas({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          ClipOval(
            child: Container(
              width: 52,
              height: 52,
              color: isDark
                  ? _DashColors.mint.withValues(alpha: 0.16)
                  : _DashColors.mint,
              child: Stack(
                alignment: Alignment.topCenter,
                clipBehavior: Clip.none,
                children: [
                  Image.asset(
                    _putraAsset,
                    width: 84,
                    height: 84,
                    fit: BoxFit.contain,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.itemGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'KARTU SANTRI DIGITAL',
                  style: TextStyle(
                    fontSize: 10.5,
                    letterSpacing: 1.1,
                    color: _DashColors.emeraldDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  santriContoh.nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : _DashColors.primaryText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'NIS ${santriContoh.nis} • Kelas ${santriContoh.kelas} • ${santriContoh.tahunAjaran}',
                  style: TextStyle(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.65)
                        : _DashColors.secondaryText,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.smallGap),
          TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(
              foregroundColor: _DashColors.emeraldDark,
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: const Text('Lihat Profil'),
          ),
        ],
      ),
    );
  }
}

/// Konten status kehadiran hari ini, dipakai bersama oleh pill di
/// hero Dashboard (langsung terlihat di layar pertama) dan kartu
/// [_KehadiranHariIni] di bawahnya.
({String pill, String judul, String detail, IconData ikon, Color warnaLight, Color warnaDark, Color bgLight})
_kontenStatusHariIni() {
  return switch (statusKehadiranHariIniContoh) {
    StatusKehadiranHarian.hadir => (
      pill: 'Masuk hari ini',
      judul: 'Masuk hari ini',
      detail: jadwalContoh.isEmpty
          ? 'Tercatat hadir di kelas'
          : 'Tercatat hadir • Pelajaran pertama ${jadwalContoh.first.jam}',
      ikon: Icons.check,
      warnaLight: _DashColors.emeraldDark,
      warnaDark: AppColors.successLight,
      bgLight: AppColors.successBg,
    ),
    StatusKehadiranHarian.izin => (
      pill: 'Izin hari ini',
      judul: 'Izin hari ini',
      detail: 'Tidak masuk hari ini dengan izin',
      ikon: Icons.assignment_outlined,
      warnaLight: _DashColors.emeraldDark,
      warnaDark: AppColors.softSage,
      bgLight: _DashColors.softSage,
    ),
    StatusKehadiranHarian.sakit => (
      pill: 'Sakit hari ini',
      judul: 'Sakit hari ini',
      detail: 'Tidak masuk hari ini karena sakit',
      ikon: Icons.healing_outlined,
      warnaLight: AppColors.warningText,
      warnaDark: AppColors.warningLight,
      bgLight: AppColors.warningBg,
    ),
  };
}

/// Kartu status kehadiran hari ini: memberi tahu wali secara
/// sekilas apakah santri masuk atau tidak hari ini, lengkap dengan
/// tanggalnya. Statusnya mengikuti [statusKehadiranHariIniContoh]
/// (nanti dari API absensi harian) dan tampilannya menyesuaikan:
/// hadir = hijau, izin = sage, sakit = emas. Ketuk kartu membuka
/// detail kehadiran di tab Akademik.
class _KehadiranHariIni extends StatelessWidget {
  const _KehadiranHariIni({required this.onTap});

  final VoidCallback onTap;

  static String _tanggalHariIni() {
    const hari = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    const bulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    final now = DateTime.now();
    return '${hari[now.weekday - 1]}, ${now.day} ${bulan[now.month - 1]} '
        '${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final status = statusKehadiranHariIniContoh;
    final konten = _kontenStatusHariIni();
    final judul = konten.judul;
    final detail = konten.detail;
    final ikon = konten.ikon;
    final warna = isDark ? konten.warnaDark : konten.warnaLight;
    final bg = konten.bgLight;

    return Semantics(
      button: true,
      label: 'Kehadiran hari ini: $judul. Lihat detail di Akademik',
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark ? warna.withValues(alpha: 0.18) : bg,
              ),
              child: Icon(ikon, color: warna, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'KEHADIRAN HARI INI',
                    style: TextStyle(
                      fontSize: 10.5,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w700,
                      color: warna,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    judul,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: isDark
                          ? Colors.white
                          : _DashColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${santriContoh.nama} • ${_tanggalHariIni()}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: mutedTextColor(context),
                    ),
                  ),
                  Text(
                    detail,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: mutedTextColor(context),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SoftTag(
                  label: status.label,
                  backgroundColor: bg,
                  textColor: isDark ? warna : _DashColors.primaryText,
                ),
                const SizedBox(height: 6),
                Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: mutedTextColor(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Kartu putih berisi 4 menu cepat dengan ikon soft 2.5D pastel.
class _MenuCepat extends StatelessWidget {
  const _MenuCepat({required this.onGoToTab});

  final ValueChanged<int> onGoToTab;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Bg pastel sudah ada di dalam masing-masing aset SVG.
    final menus = <(String, String, int)>[
      (_akademikSvg, 'Akademik', 1),
      (_bayarSvg, 'Bayar', 2),
      (_historySvg, 'History', 3),
      (_pengaturanSvg, 'Pengaturan', 4),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        boxShadow: AppShadows.card(isDark: isDark),
      ),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Row(
        children: [
          for (final (svg, label, tab) in menus)
            Expanded(
              child: InkWell(
                onTap: () => onGoToTab(tab),
                borderRadius: BorderRadius.circular(16),
                hoverColor: _DashColors.emerald.withValues(alpha: 0.06),
                splashColor: _DashColors.emerald.withValues(alpha: 0.10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: [
                      // Tile pastel ±52dp berasal dari dalam aset SVG.
                      SvgPicture.asset(
                        svg,
                        width: 63,
                        height: 63,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 11.5,
                          color: isDark
                              ? Colors.white
                              : _DashColors.primaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Ringkasan akademik yang "hidup" — perhitungan & animasi existing.
class _RingkasanAkademik extends StatefulWidget {
  const _RingkasanAkademik({super.key, required this.playTrigger});

  final int playTrigger;

  @override
  State<_RingkasanAkademik> createState() => _RingkasanAkademikState();
}

class _RingkasanAkademikState extends State<_RingkasanAkademik>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _hadirAnim;
  late final Animation<double> _nilaiAnim;

  static double get _fraksiHadir => totalHariEfektifContoh == 0
      ? 0
      : (hadirContoh / totalHariEfektifContoh).clamp(0.0, 1.0);

  static double get _rataNilai {
    if (nilaiContoh.isEmpty) return 0;
    final total = nilaiContoh.fold<double>(0, (sum, n) => sum + n.nilai);
    return total / nilaiContoh.length;
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    );
    _hadirAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
    );
    _nilaiAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.25, 0.95, curve: Curves.easeOut),
    );
    if (widget.playTrigger > 0) _controller.forward();
  }

  @override
  void didUpdateWidget(_RingkasanAkademik oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.playTrigger != oldWidget.playTrigger && widget.playTrigger > 0) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final hadirT = _hadirAnim.value;
        final nilaiT = _nilaiAnim.value;
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _StatCard(
                  svg: _kehadiranSvg,
                  label: 'Kehadiran bulan ini',
                  value: '${(_fraksiHadir * 100 * hadirT).round()}%',
                  sub: '${(hadirContoh * hadirT).round()} hari hadir',
                  tint: _DashColors.softSage,
                  barColor: _DashColors.emerald,
                  progress: _fraksiHadir * hadirT,
                ),
              ),
              const SizedBox(width: AppSpacing.itemGap),
              Expanded(
                child: _StatCard(
                  svg: _nilaiSvg,
                  label: 'Rata-rata nilai',
                  value: formatDesimal(_rataNilai * nilaiT),
                  sub: '${nilaiContoh.length} mata pelajaran',
                  tint: _DashColors.softAmber,
                  barColor: _DashColors.goldenAmber,
                  progress: (_rataNilai / 100 * nilaiT).clamp(0.0, 1.0),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Kartu statistik: latar pastel lembut, ikon SVG soft 2.5D, angka besar.
class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.svg,
    required this.label,
    required this.value,
    required this.sub,
    required this.tint,
    required this.barColor,
    this.progress,
  });

  final String svg;
  final String label;
  final String value;
  final String sub;
  final Color tint;
  final Color barColor;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? tint.withValues(alpha: 0.16) : tint,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.10)
              : Color.lerp(tint, _DashColors.deepForest, 0.10)!,
        ),
        boxShadow: [
          BoxShadow(
            color: _DashColors.deepForest.withValues(alpha: 0.05),
            blurRadius: 12,
            spreadRadius: -4,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bg pastel sudah ada di dalam aset SVG (tile ±44dp).
          SvgPicture.asset(svg, width: 54, height: 54, fit: BoxFit.contain),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: isDark ? Colors.white : _DashColors.deepForest,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : _DashColors.primaryText,
            ),
          ),
          Text(
            sub,
            style: TextStyle(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.65)
                  : _DashColors.secondaryText,
              fontSize: 12,
            ),
          ),
          if (progress != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: LinearProgressIndicator(
                value: progress!.clamp(0.0, 1.0),
                minHeight: 6,
                backgroundColor: isDark
                    ? Colors.white.withValues(alpha: 0.15)
                    : Colors.white.withValues(alpha: 0.65),
                valueColor: AlwaysStoppedAnimation(barColor),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Pengumuman: heading memakai ikon SVG (satu-satunya ikon pengumuman),
/// card utama memakai background Playful Abstract dengan teks di kiri
/// tanpa ikon, dan card reguler berupa teks minimalis di atas putih
/// (teks & item existing dipertahankan).
class _Pengumuman extends StatelessWidget {
  const _Pengumuman();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DashSectionTitle(
          svg: _pengumumanSvg,
          bg: _DashColors.softSage,
          title: 'Pengumuman',
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            // Fallback cream yang sama dengan rect pada SVG pattern.
            color: _DashColors.cream,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.10)
                  : _DashColors.border,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                // Layer paling belakang: ornamen abstrak di kanan.
                Positioned.fill(
                  child: SvgPicture.asset(
                    _pengumumanPatternSvg,
                    fit: BoxFit.cover,
                    alignment: Alignment.centerRight,
                  ),
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    // Cadangkan sisi kanan untuk ornamen agar teks tidak
                    // bertabrakan dengannya; proporsional terhadap lebar
                    // card (posisi ornamen mengikuti lebar SVG) dengan
                    // batas atas agar teks tetap lapang di layar lebar.
                    // Di viewport sempit card lebih tinggi dan pola yang
                    // di-cover ikut membesar, sehingga ornamen bergeser ke
                    // kiri — cadangan kanan diperbesar agar keterbacaan
                    // teks tetap terjaga.
                    final fraction = constraints.maxWidth >= 600 ? 0.30 : 0.48;
                    final rightReserve = (constraints.maxWidth * fraction)
                        .clamp(16.0, 160.0);
                    return Padding(
                      padding: EdgeInsets.fromLTRB(16, 15, rightReserve, 15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Pembayaran SPP Desember',
                            style: TextStyle(
                              color: _DashColors.announcementTitle,
                              fontSize: 17,
                              height: 1.2,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Mohon dilunasi sebelum 10 Desember 2026 — pilih Bank Al-Amien atau Cash di menu Bayar.',
                            style: TextStyle(
                              color: _DashColors.announcementDescription,
                              fontSize: 13,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.itemGap),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pertemuan wali santri',
                style: TextStyle(
                  color: isDark ? Colors.white : _DashColors.primaryText,
                  fontSize: 16,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Sabtu, 19 Desember 2026 pukul 09.00 di aula pondok.',
                style: TextStyle(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.65)
                      : _DashColors.secondaryText,
                  fontSize: 13,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
