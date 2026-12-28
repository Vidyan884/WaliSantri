import 'dart:math' as math;
import 'dart:ui' show FontFeature, ImageFilter, TileMode;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../app/app_theme.dart';
import '../data/dummy_data.dart';
import '../widgets/app_toast.dart';
import '../widgets/common_widgets.dart';

/// Aset kartu santri digital dan ikon Soft 2.5D yang sama dengan
/// Dashboard. Lanyard + holder memakai satu aset terpadu 360x1150
/// (`lanyard_idcard_holder_emerald.svg`, pattern sudah berupa path
/// eksplisit sehingga kompatibel dengan flutter_svg); aset lanyard/
/// holder lama tetap dipertahankan di project sebagai cadangan.
const _lanyardHolderSvg = 'assets/images/lanyard_idcard_holder_emerald.svg';
const _cardBackgroundSvg = 'assets/images/santri_card_background_gold.svg';
const _putraAsset = 'assets/images/characters/santri_putra.png';
const _logoAsset = 'assets/images/logo-al-amien.webp';
const _bayarSvg = 'assets/images/icons/bayar.svg';
const _akademikSvg = 'assets/images/icons/akademik.svg';
const _kehadiranSvg = 'assets/images/icons/kehadiran.svg';
const _nilaiSvg = 'assets/images/icons/nilai.svg';
const _scheduleSvg = 'assets/images/icons/icon_schedule.svg';
const _subjectsSvg = 'assets/images/icons/icon_subjects.svg';
const _reportSvg = 'assets/images/icons/icon_report.svg';
const _mathematicsSvg = 'assets/images/icons/icon_mathematics.svg';
const _arabicSvg = 'assets/images/icons/icon_arabic.svg';
const _fiqihSvg = 'assets/images/icons/icon_fiqih.svg';
const _scienceSvg = 'assets/images/icons/icon_science.svg';

/// Logo/ikon per mata pelajaran berdasarkan nama mapelnya. Dipakai
/// bersama oleh Jadwal hari ini dan Kehadiran per mata pelajaran
/// agar logo tiap mapel selalu sama di kedua bagian; mapel lain
/// memakai fallback ikon akademik yang sudah tersedia.
String _ikonMapelUntuk(String mapel) => switch (mapel) {
  'Matematika' => _mathematicsSvg,
  'Bahasa Arab' => _arabicSvg,
  'Fiqih' => _fiqihSvg,
  'IPA' => _scienceSvg,
  _ => _akademikSvg,
};

/// Lebar konten minimum untuk layout dua kolom (kartu kiri + 3 section
/// kanan). Konten dibatasi shell sampai 760, jadi 680 memastikan kolom
/// kanan tetap lega (>= ~460) sementara tablet 768 sudah dua kolom.
const _twoColumnMinWidth = 680.0;

/// Warna aksen khusus halaman Akademik (lokal file ini).
abstract final class _AkademikColors {
  static const gold = Color(0xFFD4B76A);
  static const sageIzin = Color(0xFF7CA98B);
  static const sageIzinBg = Color(0xFFE2EFE3);
  static const mutedGoldSakit = Color(0xFFC9A24B);
  // Varian terang untuk mode gelap (legenda, bar, label status).
  static const sageIzinLight = Color(0xFFA9D3B2);
  static const goldLight = Color(0xFFE7C77E);
}

/// Halaman Data Akademik — urutan: Pembayaran Akademik, Jadwal,
/// Kehadiran, Nilai. Bagian Nilai terakhir sendiri yang Coming Soon
/// (fitur Nilai/Rapor belum tersedia); Pembayaran, Jadwal, dan
/// Kehadiran sudah menampilkan data sungguhan.
class AkademikScreen extends StatefulWidget {
  const AkademikScreen({
    super.key,
    this.isVisible = false,
    required this.onBayarAkademik,
  });

  /// True saat tab Akademik sedang tampil.
  final bool isVisible;

  /// Pindah ke tab Bayar dengan kategori Akademik terpilih.
  final VoidCallback onBayarAkademik;

  @override
  State<AkademikScreen> createState() => _AkademikScreenState();
}

class _AkademikScreenState extends State<AkademikScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _kehadiranKey = GlobalKey();
  bool _kehadiranTerlihat = false;
  int _kehadiranPlay = 0;

  /// Bertambah tiap tab Akademik dibuka; memutar ulang animasi ID
  /// card jatuh-digantung (_DigitalSantriCard).
  int _kartuPlay = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _periksaVisibilitas());
  }

  @override
  void didUpdateWidget(AkademikScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isVisible && !oldWidget.isVisible) {
      // Animasi ID card digantung berputar ulang setiap tab dibuka.
      _kartuPlay++;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _periksaVisibilitas(),
      );
    } else if (!widget.isVisible && oldWidget.isVisible) {
      _kehadiranTerlihat = false;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Animasi bagian Kehadiran berjalan saat bagiannya masuk viewport
  /// karena scroll (atau sudah terlihat saat tab dibuka di layar
  /// tinggi). Keluar viewport mereset flag agar masuk berikutnya
  /// memutar ulang.
  void _periksaVisibilitas() {
    if (!mounted) return;
    if (!widget.isVisible) {
      _kehadiranTerlihat = false;
      return;
    }
    _kehadiranTerlihat = _periksaSatu(
      _kehadiranKey,
      _kehadiranTerlihat,
      () => setState(() => _kehadiranPlay++),
    );
  }

  /// Mengembalikan status terlihat terbaru untuk satu bagian; memanggil
  /// [onEnter] hanya pada transisi tidak-terlihat → terlihat.
  bool _periksaSatu(GlobalKey key, bool sudahTerlihat, VoidCallback onEnter) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached) return sudahTerlihat;
    final topLeft = box.localToGlobal(Offset.zero);
    final screenHeight = MediaQuery.sizeOf(context).height;
    final terlihat =
        topLeft.dy < screenHeight - 60 && topLeft.dy + box.size.height > 0;
    if (terlihat && !sudahTerlihat) onEnter();
    return terlihat;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsif berdasarkan lebar konten aktual (shell membatasi
        // konten sampai 760 untuk semua tab): >=680 dua kolom — kartu
        // santri digital di kiri (30%), Pembayaran + Jadwal di kanan
        // (70%), sejajar atas; Kehadiran Bulan Ini full width di bawah
        // kedua kolom. Di bawahnya satu kolom dengan kartu di tengah atas
        // lalu section berurutan.
        final contentW = constraints.maxWidth;
        final isWide = contentW >= _twoColumnMinWidth;
        final horizontal = contentW >= AppBreakpoints.tablet ? 28.0 : 20.0;
        final innerW = contentW - horizontal * 2;

        // Kolom kanan atas hanya Pembayaran + Jadwal.
        final rightColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _PembayaranAkademik(onBayar: widget.onBayarAkademik),
            const SizedBox(height: 20),
            const _JadwalHariIni(),
          ],
        );

        // Ukuran komponen terpadu (360x1150): lebar mengikuti kolom kiri
        // (30% dikurangi gap); faktor 0.96 membuat tinggi total komponen
        // mendekati tinggi kolom kanan (Pembayaran + Jadwal) tanpa
        // meregangkan aset.
        final wideCardW = (innerW - 20) * 0.30 * 0.96;

        return NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => _periksaVisibilitas(),
            );
            return false;
          },
          child: ListView(
            controller: _scrollController,
            padding: EdgeInsets.fromLTRB(horizontal, 8, horizontal, 32),
            children: [
              if (isWide)
                // Atas lanyard sejajar atas Pembayaran; bawah holder
                // mendekati bawah Jadwal (tinggi total kartu mengikuti
                // proporsi badan kartu + tali penuh, tanpa meregangkan).
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 30,
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: _DigitalSantriCard(
                          width: wideCardW,
                          playTrigger: _kartuPlay,
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(flex: 70, child: rightColumn),
                  ],
                )
              else ...[
                Center(
                  child: _DigitalSantriCard(
                    width: (innerW * 0.62).clamp(160.0, 232.0),
                    playTrigger: _kartuPlay,
                  ),
                ),
                const SizedBox(height: 24),
                rightColumn,
              ],
              const SizedBox(height: 24),
              // Kehadiran Bulan Ini full width di bawah dua kolom.
              _KehadiranBulanIni(
                key: _kehadiranKey,
                playTrigger: _kehadiranPlay,
              ),
              const SizedBox(height: 24),
              _KehadiranPerMapelSection(
                isWide: isWide,
                playTrigger: _kehadiranPlay,
              ),
              const SizedBox(height: 24),
              // Bagian Nilai terakhir sendiri yang Coming Soon — fitur
              // Nilai/Rapor belum tersedia, jadi tidak ada daftar nilai
              // yang ditampilkan di sini dulu.
              const _ComingSoonNilai(),
            ],
          ),
        );
      },
    );
  }
}

/// Pembayaran akademik di halaman ini: daftar tagihan Akademik yang
/// belum dibayar beserta totalnya. Ketuk tombol bayar untuk pindah ke
/// tab Bayar dengan kategori Akademik terpilih — pembayaran di sini
/// bukan Coming Soon; yang Coming Soon hanya fitur Nilai/Rapor.
class _PembayaranAkademik extends StatelessWidget {
  const _PembayaranAkademik({required this.onBayar});

  /// Pindah ke tab Bayar (kategori Akademik terpilih).
  final VoidCallback onBayar;

  @override
  Widget build(BuildContext context) {
    final tagihan = tagihanContoh
        .where((t) => t.kategori == KategoriTagihan.akademik)
        .toList();
    final total = tagihan.fold<int>(0, (sum, t) => sum + t.nominal);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _AkademikSectionHeader(
          svg: _bayarSvg,
          title: 'Pembayaran Akademik',
          trailing: SoftTag(label: '${tagihan.length} tagihan'),
        ),
        AppCard(
          child: tagihan.isEmpty
              ? Row(
                  children: [
                    const IconTile(
                      icon: Icons.task_alt_outlined,
                      size: 44,
                      iconSize: 22,
                    ),
                    const SizedBox(width: AppSpacing.itemGap),
                    Expanded(
                      child: Text(
                        'Tidak ada tagihan akademik yang belum dibayar.',
                        style: TextStyle(
                          color: mutedTextColor(context),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < tagihan.length; i++) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tagihan[i].label,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Jatuh tempo ${tagihan[i].jatuhTempo}',
                                  style: TextStyle(
                                    color: mutedTextColor(context),
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.smallGap),
                          Text(
                            formatRupiah(tagihan[i].nominal),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                              color:
                                  Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? AppColors.primary
                                  : AppColors.primaryDark,
                            ),
                          ),
                        ],
                      ),
                      if (i != tagihan.length - 1) ...[
                        const SizedBox(height: AppSpacing.itemGap),
                        Divider(
                          height: 1,
                          color: Theme.of(context).colorScheme.outlineVariant,
                        ),
                        const SizedBox(height: AppSpacing.itemGap),
                      ],
                    ],
                    const SizedBox(height: AppSpacing.cardPadding),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Total tagihan Akademik',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        Text(
                          formatRupiah(total),
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.cardPadding),
                    PrimaryButton(
                      label: 'Bayar Tagihan Akademik',
                      icon: Icons.account_balance_wallet_outlined,
                      onPressed: onBayar,
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// Judul section halaman Akademik dengan ikon SVG Soft 2.5D — pola sama
/// dengan heading Dashboard (widget SectionTitle bersama tidak diubah).
class _AkademikSectionHeader extends StatelessWidget {
  const _AkademikSectionHeader({
    required this.svg,
    required this.title,
    this.trailing,
  });

  final String svg;
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.itemGap),
      child: Row(
        children: [
          // Background tile sudah ada di dalam aset SVG (tile 36dp dari box 44).
          SvgPicture.asset(svg, width: 44, height: 44, fit: BoxFit.contain),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : AppColors.primaryText,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Kartu santri digital portrait dalam satu aset terpadu 360x1150:
/// tali lanyard, ring, kail, dan holder transparan digambar satu SVG
/// utuh di layer depan, dengan background kartu gold dan konten
/// identitas di belakangnya mengikuti koordinat aset (kartu pada
/// x20 y396, ukuran 320x732). Satu skala `width / 360` untuk seluruh
/// layer sehingga sambungan kail ke slot holder selalu utuh.
///
/// Animasi masuk "digantung": saat [playTrigger] berubah (tab
/// Akademik dibuka), seluruh komponen — tali lanyard termasuk —
/// jatuh dari atas viewport lalu bergoyang pendulum yang mengecil
/// dengan pivot di puncak lanyard, seperti ID card yang baru saja
/// digantungkan. Reduced motion menonaktifkan animasi ini.
class _DigitalSantriCard extends StatefulWidget {
  const _DigitalSantriCard({required this.width, required this.playTrigger});

  /// Lebar total komponen (unit aset 360).
  final double width;

  /// Bertambah setiap tab Akademik dibuka; perubahan memutar ulang
  /// animasi jatuh-digantung.
  final int playTrigger;

  /// Pisahkan field gabungan `Asrama Al-Farabi - Kamar 12` menjadi asrama
  /// dan kamar untuk tampilan kartu, tanpa mengubah model/data sumber.
  static ({String asrama, String kamar}) _pisahAsrama(String raw) {
    var s = raw.trim();
    if (s.toLowerCase().startsWith('asrama ')) {
      s = s.substring('asrama '.length).trim();
    }
    final parts = s.split(RegExp(r'\s*-\s*Kamar\s+', caseSensitive: false));
    if (parts.length == 2) {
      return (asrama: parts[0].trim(), kamar: parts[1].trim());
    }
    return (asrama: s, kamar: '-');
  }

  @override
  State<_DigitalSantriCard> createState() => _DigitalSantriCardState();
}

class _DigitalSantriCardState extends State<_DigitalSantriCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    if (widget.playTrigger > 0) _controller.forward();
  }

  @override
  void didUpdateWidget(_DigitalSantriCard oldWidget) {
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
    final width = widget.width;
    final scale = width / 360;
    final cardW = 320 * scale;
    final cardH = 732 * scale;
    final k = scale;
    final santri = santriContoh;
    final pisah = _DigitalSantriCard._pisahAsrama(santri.asrama);

    final photoW = cardW * 158 / 320;
    final photoH = cardW * 196 / 320;
    final logoSize = cardH * 0.095;

    Widget info(String label, String value, {bool last = false}) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: (12 * k).clamp(6.5, 11.5),
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: const Color(0xFF5F7D6B),
            ),
          ),
          SizedBox(height: 2 * k + 1),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: (18.5 * k).clamp(9.5, 15.5),
              height: 1.2,
              fontWeight: FontWeight.w700,
              color: AppColors.forest,
            ),
          ),
          if (!last) ...[
            SizedBox(height: 15 * k + 3),
            Container(height: 1, color: const Color(0xFFA8BCA8)),
            SizedBox(height: 15 * k + 3),
          ],
        ],
      );
    }

    // --- Soft floating shadow (arah cahaya kiri atas → kanan bawah) ---
    // Warna bayangan #123D30; di dark mode dipakai hijau nyaris hitam
    // agar bayangan tetap terbaca sebagai gelap, bukan halo terang.
    // `unit` menormalkan blur/offset terhadap lebar render komponen
    // (~200px tipikal) supaya proporsional di mobile sampai desktop.
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final shadowColor = isDark
        ? const Color(0xFF04120D)
        : const Color(0xFF123D30);
    final unit = (width / 200).clamp(0.8, 1.3).toDouble();
    // Ruang ekstra di sekeliling komponen agar blur + offset bayangan
    // tidak terpotong layer (layout tidak berubah: padding ini hanya
    // ruang lukis di dalam layer bayangan, bukan ukuran komponen).
    final pad = 34.0 * unit;

    // Siluet senyawa dari aset terpadu: salinan SVG yang di-tint solid
    // (BlendMode.srcIn mempertahankan alpha mask asli), digeser searah
    // cahaya lalu di-blur — bayangan mengikuti bentuk tali, ring, kait,
    // dan frame holder, bukan bounding box.
    Widget siluetBayangan({
      required double sigma,
      required double alpha,
      required Offset offset,
    }) {
      return Positioned(
        left: -pad + offset.dx,
        top: -pad + offset.dy,
        width: width + pad * 2,
        height: 1150 * scale + pad * 2,
        child: IgnorePointer(
          child: Padding(
            padding: EdgeInsets.all(pad),
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(
                sigmaX: sigma,
                sigmaY: sigma,
                tileMode: TileMode.decal,
              ),
              child: SvgPicture.asset(
                _lanyardHolderSvg,
                width: width,
                height: 1150 * scale,
                fit: BoxFit.contain,
                colorFilter: ColorFilter.mode(
                  shadowColor.withValues(alpha: alpha),
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ),
      );
    }

    final kartu = SizedBox(
      width: width,
      height: 1150 * scale,
      child: Stack(
        // Clip bebas agar lukisan bayangan yang meluber keluar ukuran
        // komponen (offset + blur) tidak terpotong tepi Stack.
        clipBehavior: Clip.none,
        children: [
          // Bayangan badan kartu/holder: siluet rounded-rect mengikuti
          // badan holder luar aset (x6 y382, 348x760, radius ~33 unit)
          // karena jendela holder transparan — bayangan solidnya berasal
          // dari kartu di dalamnya. BlurRadius akhir ~14-20px render.
          Positioned(
            left: 6 * scale,
            top: 382 * scale,
            width: 348 * scale,
            height: 760 * scale,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(33 * scale),
                boxShadow: [
                  BoxShadow(
                    color: shadowColor.withValues(alpha: isDark ? 0.30 : 0.17),
                    blurRadius: 28 * scale + 3,
                    offset: Offset(5 * unit, 7 * unit),
                  ),
                ],
              ),
            ),
          ),
          // Bayangan siluet keseluruhan (tali lanyard, ring, kait, dan
          // frame holder): tipis dan lembut, offset (3, 4)px render,
          // blur setara blurRadius ~5px.
          siluetBayangan(
            sigma: 3.0 * unit,
            alpha: isDark ? 0.22 : 0.13,
            offset: Offset(3 * unit, 4 * unit),
          ),
          // Layer 1+2: background kartu dan konten identitas, mengikuti
          // koordinat kartu pada aset terpadu (x20 y396 320x732).
          Positioned(
            left: 20 * scale,
            top: 396 * scale,
            width: cardW,
            height: cardH,
            child: Stack(
              children: [
                Positioned.fill(
                  child: SvgPicture.asset(
                    _cardBackgroundSvg,
                    width: cardW,
                    height: cardH,
                    fit: BoxFit.fill,
                  ),
                ),
                // Pasfoto karakter santri putra (aset Dashboard),
                // crop kepala-dada di atas background emerald dengan
                // bingkai ganda putih + emerald.
                Positioned(
                  left: cardW * (124 / 320) - photoW / 2,
                  top: cardH * 0.055,
                  width: photoW,
                  height: photoH,
                  child: Container(
                    padding: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: AppColors.forest, width: 1.6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: ColoredBox(
                        color: AppColors.emerald,
                        child: Image.asset(
                          _putraAsset,
                          fit: BoxFit.cover,
                          alignment: Alignment.center,
                        ),
                      ),
                    ),
                  ),
                ),
                // Identitas vertikal di area ivory (di bawah foto).
                Positioned(
                  left: cardW * 16 / 320,
                  top: cardH * 0.345,
                  width: cardW * 216 / 320,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      info('NIS', santri.nis),
                      info('NAMA', santri.nama),
                      info('ASRAMA', pisah.asrama),
                      info('KAMAR', pisah.kamar, last: true),
                    ],
                  ),
                ),
                // Tulisan vertikal pada strip emerald kanan;
                // berhenti jauh sebelum ornamen gold di kanan bawah.
                Positioned(
                  left: cardW * 248 / 320,
                  top: cardH * 0.04,
                  width: cardW * 72 / 320,
                  height: cardH * 0.60,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: RotatedBox(
                      quarterTurns: -1,
                      child: Text(
                        'PONDOK PESANTREN AL-AMIEN',
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'serif',
                          fontSize: (cardW * 72 / 320 * 0.27).clamp(8.5, 15.0),
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.6,
                          color: const Color(0xFFFAFAF7),
                        ),
                      ),
                    ),
                  ),
                ),
                // Logo resmi + barcode dekoratif di bagian bawah
                // area ivory, dipisahkan divider vertikal tipis.
                Positioned(
                  left: cardW * 16 / 320,
                  top: cardH * 0.815,
                  width: cardW * 216 / 320,
                  height: logoSize,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: logoSize,
                        height: logoSize,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(logoSize * 0.22),
                          border: Border.all(
                            color: AppColors.forest.withValues(alpha: 0.35),
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            logoSize * 0.22 - 1,
                          ),
                          child: Image.asset(
                            _logoAsset,
                            width: logoSize,
                            height: logoSize,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      SizedBox(width: 10 * k + 4),
                      Container(
                        width: 1,
                        height: logoSize * 0.72,
                        color: const Color(0xFFA8BCA8),
                      ),
                      SizedBox(width: 10 * k + 4),
                      _BarcodeDekoratif(
                        width: cardW * 0.32,
                        height: logoSize * 0.72,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Contact shadow lokal pada pertemuan kait dengan lubang
          // holder (slot aset x161-199 y355-383): pil bayangan kecil
          // tepat di belakang kait, di bawah Layer 3, sehingga detail
          // lubang dan transparansi holder tetap digambar aset di atasnya.
          Positioned(
            left: 154 * scale,
            top: 356 * scale,
            width: 52 * scale,
            height: 26 * scale,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13 * scale),
                  boxShadow: [
                    BoxShadow(
                      color: shadowColor.withValues(
                        alpha: isDark ? 0.38 : 0.30,
                      ),
                      blurRadius: 5 * unit + 2,
                      offset: Offset(1 * unit, 2 * unit),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Layer 3: lanyard + holder terpadu; kail digambar aset di
          // depan slot holder sehingga terlihat benar-benar mengait.
          Positioned.fill(
            child: SvgPicture.asset(
              _lanyardHolderSvg,
              width: width,
              height: 1150 * scale,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );

    // Animasi masuk "digantung": fase jatuh (t <= landAt) komponen
    // turun dari atas viewport dengan akselerasi kuadrat (rasa
    // gravitasi) dan tilt awal kecil yang menghilang; begitu tali
    // "menegang" di posisi akhir, fase pendulum mengambil alih —
    // sudut dan pantulan vertikal kecil sama-sama berupa sinus yang
    // mengecil (damped), berakhir persis di posisi diam. Pivot
    // rotasi di puncak lanyard (titik atas komponen, origin relatif
    // pusat = (0, -tinggi/2)) sehingga kartu berayun menggantung,
    // bukan berputar di tengah badannya. Anak statis diteruskan
    // sebagai `child` AnimatedBuilder agar pohon kartu (SVG, foto,
    // teks) tidak dibangun ulang tiap frame.
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: _controller,
      child: kartu,
      builder: (context, child) {
        if (reduceMotion) return child!;
        final t = _controller.value;
        final h = 1150 * scale;
        const landAt = 0.36;
        final drop = h * 0.62;
        final double dy;
        final double angle;
        if (t <= landAt) {
          final f = t / landAt;
          dy = -drop * (1 - f * f);
          angle = -0.018 * (1 - f);
        } else {
          final u = (t - landAt) / (1 - landAt);
          angle = 0.06 * math.sin(u * math.pi * 5) * math.exp(-2.4 * u);
          dy = drop * 0.02 * math.sin(u * math.pi * 4) * math.exp(-3 * u);
        }
        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.rotate(
            angle: angle,
            origin: Offset(0, -h / 2),
            child: child,
          ),
        );
      },
    );
  }
}

/// Barcode dekoratif murni visual (belum ada barcode fungsional di sistem).
class _BarcodeDekoratif extends StatelessWidget {
  const _BarcodeDekoratif({required this.width, required this.height});

  final double width;
  final double height;

  static const _pola = <double>[
    3,
    1,
    2,
    1,
    4,
    1,
    2,
    3,
    1,
    1,
    2,
    4,
    1,
    3,
    1,
    2,
    1,
    3,
    2,
    1,
    4,
    1,
    2,
    3,
  ];

  @override
  Widget build(BuildContext context) {
    final totalUnit = _pola.fold<double>(0, (sum, p) => sum + p) + _pola.length;
    final unit = width / totalUnit;
    final children = <Widget>[];
    for (var i = 0; i < _pola.length; i++) {
      if (i > 0) children.add(SizedBox(width: unit));
      children.add(
        Container(
          width: _pola[i] * unit,
          height: height,
          color: AppColors.forest,
        ),
      );
    }
    return Row(mainAxisSize: MainAxisSize.min, children: children);
  }
}

class _JadwalHariIni extends StatelessWidget {
  const _JadwalHariIni();

  /// Lebar kolom jam: badge jam terlebar (terukur dari teksnya dengan
  /// gaya yang sama, termasuk skala teks aksesibilitas) + padding
  /// horizontal badge. Semua baris memakai lebar kolom yang sama ini
  /// sehingga badge jam, nama mapel, dan guru lurus ke bawah — tidak
  /// lagi bergeser per baris mengikuti lebar badge masing-masing
  /// (mis. "10.15" lebih sempit daripada "07.00" pada font proporsional).
  double _lebarKolomJam(BuildContext context) {
    const style = TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      fontFeatures: [FontFeature.tabularFigures()],
    );
    final scaler = MediaQuery.textScalerOf(context);
    var widest = 0.0;
    for (final jadwal in jadwalContoh) {
      final painter = TextPainter(
        text: TextSpan(text: jadwal.jam, style: style),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout();
      widest = math.max(widest, painter.width);
    }
    return widest + 18; // padding horizontal badgeWaktu (9 × 2)
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final jamColWidth = _lebarKolomJam(context);

    Widget badgeWaktu(String jam) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.primaryLight.withValues(alpha: 0.16)
              : AppColors.primaryLight,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          jam,
          maxLines: 1,
          style: TextStyle(
            // Tabular figures: digit selebar seragam; di mode gelap
            // emerald pekat diganti varian terang agar terbaca.
            color: isDark ? AppColors.successLight : AppColors.primaryDark,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      );
    }

    Widget badgeRuang(String ruang) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.infoBg.withValues(alpha: 0.20)
              : AppColors.infoBg,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          ruang,
          maxLines: 1,
          style: TextStyle(
            // infoText pekat nyaris tak terlihat di mode gelap.
            color: isDark ? AppColors.infoLight : AppColors.infoText,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    // Logo mapel adalah kolom tersendiri di depan; teks guru mulai
    // tepat sejajar tepi kiri nama mapel di atasnya (kolom yang sama).
    Widget guruRow(String guru) {
      return Text(
        guru,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: mutedTextColor(context), fontSize: 12.5),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _AkademikSectionHeader(
          svg: _scheduleSvg,
          title: 'Jadwal hari ini',
          trailing: SoftTag(label: '${jadwalContoh.length} pelajaran'),
        ),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Satu pola untuk semua lebar agar kolom-kolomnya lurus:
              // kolom jam selebar badge terlebar ([jamColWidth]), lalu
              // logo mapel, lalu kolom isi (mapel + guru, tepi kiri
              // teksnya sama persis).
              // Badge ruang: di kanan atas sejajar mapel bila lebar
              // (>= 400 — dinaikkan dari 360 karena sekarang ada kolom
              // logo mapel, agar nama mapel dan guru tidak terpotong);
              // bila sempit, turun ke baris ketiga di kolom isi.
              final narrow = constraints.maxWidth < 400;
              return Column(
                children: [
                  for (var i = 0; i < jadwalContoh.length; i++) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: jamColWidth,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: badgeWaktu(jadwalContoh[i].jam),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Logo mapel — sama persis dengan yang dipakai
                          // Kehadiran per mata pelajaran (36×36, dari
                          // _ikonMapelUntuk), ditempatkan di antara jam
                          // dan nama mapel.
                          SvgPicture.asset(
                            _ikonMapelUntuk(jadwalContoh[i].mapel),
                            width: 36,
                            height: 36,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  jadwalContoh[i].mapel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                guruRow(jadwalContoh[i].guru),
                                if (narrow) ...[
                                  const SizedBox(height: 5),
                                  badgeRuang(jadwalContoh[i].ruang),
                                ],
                              ],
                            ),
                          ),
                          if (!narrow) ...[
                            const SizedBox(width: 8),
                            Padding(
                              padding: const EdgeInsets.only(top: 1),
                              child: badgeRuang(jadwalContoh[i].ruang),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (i != jadwalContoh.length - 1)
                      Divider(height: 1, color: scheme.outlineVariant),
                  ],
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Kehadiran bulan ini yang "hidup": lingkaran persentase berputar
/// mengisi sambil angkanya menghitung naik, legenda hari ikut
/// menghitung bergantian, dan bar segmentasinya tumbuh dari kiri.
/// Kehadiran per mata pelajaran kini section tersendiri full width
/// di bawah layout dua kolom ([_KehadiranPerMapelSection]).
/// Animasi berjalan setiap kali bagian ini masuk viewport saat
/// di-scroll ([playTrigger] bertambah dari parent).
class _KehadiranBulanIni extends StatefulWidget {
  const _KehadiranBulanIni({super.key, required this.playTrigger});

  final int playTrigger;

  @override
  State<_KehadiranBulanIni> createState() => _KehadiranBulanIniState();
}

class _KehadiranBulanIniState extends State<_KehadiranBulanIni>
    with SingleTickerProviderStateMixin {
  static const _hadir = hadirContoh;
  static const _izin = izinContoh;
  static const _sakit = sakitContoh;
  static const _totalHari = totalHariEfektifContoh;

  late final AnimationController _controller;
  late final Animation<double> _circleAnim;
  late final Animation<double> _hadirAnim;
  late final Animation<double> _izinAnim;
  late final Animation<double> _sakitAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    );
    Animation<double> interval(double begin, double end) => CurvedAnimation(
      parent: _controller,
      curve: Interval(begin, end, curve: Curves.easeOut),
    );
    _circleAnim = interval(0.0, 0.65);
    _hadirAnim = interval(0.15, 0.75);
    _izinAnim = interval(0.35, 0.85);
    _sakitAnim = interval(0.50, 0.95);
    if (widget.playTrigger > 0) _controller.forward();
  }

  @override
  void didUpdateWidget(_KehadiranBulanIni oldWidget) {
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
    final muted = mutedTextColor(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Varian terang di mode gelap agar titik legenda & segmen bar
    // (sage/gold redup) tetap terlihat di atas kartu gelap.
    final hadirColor = isDark ? AppColors.success : AppColors.primary;
    final izinColor = isDark
        ? _AkademikColors.sageIzinLight
        : _AkademikColors.sageIzin;
    final sakitColor = isDark
        ? _AkademikColors.goldLight
        : _AkademikColors.mutedGoldSakit;
    // Guard total 0 (data API kosong) dan clamp agar indikator tidak assert.
    final persen = _totalHari == 0
        ? 0.0
        : (_hadir / _totalHari).clamp(0.0, 1.0);
    final circleSize = MediaQuery.sizeOf(context).width >= 700
        ? 124.0
        : MediaQuery.sizeOf(context).width >= 600
        ? 112.0
        : 100.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _AkademikSectionHeader(
          svg: _kehadiranSvg,
          title: 'Kehadiran bulan ini',
        ),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final circleT = _circleAnim.value;
                return Column(
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          width: circleSize,
                          height: circleSize,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: circleSize,
                                height: circleSize,
                                child: CircularProgressIndicator(
                                  value: persen * circleT,
                                  strokeWidth: 10,
                                  backgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.outlineVariant,
                                  valueColor: const AlwaysStoppedAnimation(
                                    AppColors.primary,
                                  ),
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${(persen * 100 * circleT).round()}%',
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    'hadir',
                                    style: TextStyle(
                                      color: muted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            children: [
                              _LegendaKehadiran(
                                warna: hadirColor,
                                label: 'Hadir',
                                jumlah: (_hadir * _hadirAnim.value).round(),
                              ),
                              const SizedBox(height: 10),
                              _LegendaKehadiran(
                                warna: izinColor,
                                label: 'Izin',
                                jumlah: (_izin * _izinAnim.value).round(),
                              ),
                              const SizedBox(height: 10),
                              _LegendaKehadiran(
                                warna: sakitColor,
                                label: 'Sakit',
                                jumlah: (_sakit * _sakitAnim.value).round(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    // Bar segmentasi yang tumbuh mengikuti angka animasi.
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final w = constraints.maxWidth;
                        double seg(int count, double t) =>
                            _totalHari == 0 || count == 0
                            ? 0
                            : w * (count / _totalHari) * t;
                        return Container(
                          height: 10,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.outlineVariant,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: seg(_hadir, _hadirAnim.value),
                                  height: 10,
                                  child: ColoredBox(color: hadirColor),
                                ),
                                SizedBox(
                                  width: seg(_izin, _izinAnim.value),
                                  height: 10,
                                  child: ColoredBox(color: izinColor),
                                ),
                                SizedBox(
                                  width: seg(_sakit, _sakitAnim.value),
                                  height: 10,
                                  child: ColoredBox(color: sakitColor),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Dari $_totalHari hari efektif bulan ini',
                      style: TextStyle(color: muted),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _LegendaKehadiran extends StatelessWidget {
  const _LegendaKehadiran({
    required this.warna,
    required this.label,
    required this.jumlah,
  });

  final Color warna;
  final String label;
  final int jumlah;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: warna, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(label)),
        Text(
          '$jumlah hari',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

/// Kehadiran per mata pelajaran (lebar penuh di bawah layout dua kolom):
/// mengikuti jadwal pelajaran (jam diambil dari [jadwalContoh] per mapel),
/// grid dua kolom di layar lebar. Bar tiap mapel beranimasi bergantian
/// mengikuti [playTrigger] yang sama dengan animasi Kehadiran bulan ini.
class _KehadiranPerMapelSection extends StatefulWidget {
  const _KehadiranPerMapelSection({
    required this.isWide,
    required this.playTrigger,
  });

  final bool isWide;
  final int playTrigger;

  @override
  State<_KehadiranPerMapelSection> createState() =>
      _KehadiranPerMapelSectionState();
}

class _KehadiranPerMapelSectionState extends State<_KehadiranPerMapelSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<Animation<double>> _anims;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    );
    Animation<double> interval(double begin, double end) => CurvedAnimation(
      parent: _controller,
      curve: Interval(begin, end, curve: Curves.easeOut),
    );
    // Tiap mapel mulai bergantian, durasi masing-masing 0.35 — sama
    // dengan pola animasi sebelumnya saat masih satu kartu.
    _anims = [
      for (var i = 0; i < kehadiranPerMapelContoh.length; i++)
        interval(
          (0.20 + i * 0.15).clamp(0.0, 0.65),
          (0.55 + i * 0.15).clamp(0.0, 1.0),
        ),
    ];
    if (widget.playTrigger > 0) _controller.forward();
  }

  @override
  void didUpdateWidget(_KehadiranPerMapelSection oldWidget) {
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

  /// Jam pelajaran satu mapel dari jadwal hari ini; null bila mapelnya
  /// tidak ada di jadwal (mis. data API berubah) — baris tetap tampil
  /// tanpa label jam.
  static String? _jamUntuk(String mapel) {
    for (final jadwal in jadwalContoh) {
      if (jadwal.mapel == mapel) return jadwal.jam;
    }
    return null;
  }

  Widget _row(BuildContext context, int i) {
    return _KehadiranMapelRow(
      item: kehadiranPerMapelContoh[i],
      jam: _jamUntuk(kehadiranPerMapelContoh[i].mapel),
      progress: _anims[i].value,
      onTap: () =>
          _bukaDetailKehadiranMapel(context, kehadiranPerMapelContoh[i]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _AkademikSectionHeader(
          svg: _subjectsSvg,
          title: 'Kehadiran per mata pelajaran',
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.itemGap),
          child: Text(
            'Ketuk mata pelajaran untuk melihat absensi per tanggal',
            style: TextStyle(color: mutedTextColor(context), fontSize: 12),
          ),
        ),
        AppCard(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              if (!widget.isWide) {
                return Column(
                  children: [
                    for (
                      var i = 0;
                      i < kehadiranPerMapelContoh.length;
                      i++
                    ) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.itemGap),
                      _row(context, i),
                    ],
                  ],
                );
              }
              // Lebar: grid dua kolom.
              return Column(
                children: [
                  for (
                    var i = 0;
                    i < kehadiranPerMapelContoh.length;
                    i += 2
                  ) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.itemGap),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: _row(context, i)),
                          const SizedBox(width: 24),
                          Expanded(
                            child: i + 1 < kehadiranPerMapelContoh.length
                                ? _row(context, i + 1)
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Baris kehadiran satu mata pelajaran: nama mapel + jam dari jadwal,
/// jumlah pertemuan yang dihadiri dan persentasenya, serta bar yang
/// terisi mengikuti [progress] animasi kartu Kehadiran. Rincian izin/
/// sakit hanya disebut bila ada, dan ikut menghitung naik bersama bar.
/// Ketuk baris membuka daftar absensi per tanggal ([onTap]).
class _KehadiranMapelRow extends StatelessWidget {
  const _KehadiranMapelRow({
    required this.item,
    required this.jam,
    required this.progress,
    required this.onTap,
  });

  final KehadiranMapel item;

  /// Jam pelajaran di jadwal hari ini, mis. "07.00 - 08.30"; null bila
  /// mapel tidak ditemukan di jadwal.
  final String? jam;

  final double progress;

  /// Buka halaman detail absensi per tanggal mata pelajaran ini.
  final VoidCallback onTap;

  // Ambang warna kehadiran: baik = emerald, sedang = kuning
  // gelap, rendah = merah gelap.
  static Color _warna(double fraksi, bool isDark) {
    if (fraksi >= 0.90) {
      return isDark ? AppColors.success : AppColors.primary;
    }
    if (fraksi >= 0.75) {
      return isDark ? AppColors.warningLight : AppColors.warningText;
    }
    return isDark ? AppColors.dangerLight : AppColors.dangerText;
  }

  @override
  Widget build(BuildContext context) {
    final t = progress.clamp(0.0, 1.0);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final warna = _warna(item.fraksiHadir, isDark);

    final rincian = <String>[
      if (item.izin > 0) 'Izin ${(item.izin * t).round()}',
      if (item.sakit > 0) 'Sakit ${(item.sakit * t).round()}',
    ];

    // Di layar sangat sempit (<340px) tag jam disembunyikan dari baris
    // nama agar tidak overflow; jam tetap disebut di baris rincian.
    // MediaQuery (bukan LayoutBuilder) supaya aman di dalam
    // IntrinsicHeight grid dua kolom.
    final tagJamTampil = jam != null && MediaQuery.sizeOf(context).width >= 340;
    final jamDiRincian = tagJamTampil ? null : jam;

    return Semantics(
      button: true,
      label: 'Lihat absensi ${item.mapel} per tanggal',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        hoverColor: AppColors.emerald.withValues(alpha: 0.06),
        splashColor: AppColors.emerald.withValues(alpha: 0.10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SvgPicture.asset(
                _ikonMapelUntuk(item.mapel),
                width: 36,
                height: 36,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.mapel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (tagJamTampil) ...[
                          const SizedBox(width: AppSpacing.smallGap),
                          SoftTag(label: jam!),
                        ],
                        const SizedBox(width: AppSpacing.tinyGap),
                        Icon(
                          Icons.chevron_right,
                          size: 18,
                          color: mutedTextColor(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${(item.hadir * t).round()}/${item.totalPertemuan} pertemuan'
                      ' • ${(item.fraksiHadir * 100 * t).round()}%'
                      '${rincian.isEmpty ? '' : ' • ${rincian.join(' • ')}'}'
                      '${jamDiRincian == null ? '' : ' • $jamDiRincian'}',
                      style: TextStyle(
                        color: mutedTextColor(context),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        // fraksiHadir sudah di-clamp 0–1 di modelnya.
                        value: (item.fraksiHadir * t).clamp(0.0, 1.0),
                        minHeight: 6,
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.outlineVariant,
                        valueColor: AlwaysStoppedAnimation(warna),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Filter daftar absensi per tanggal di [_DetailAbsensiMapelScreen].
enum _FilterAbsensi { semua, hadir, izin, sakit }

extension on _FilterAbsensi {
  String get label => switch (this) {
    _FilterAbsensi.semua => 'Semua',
    _FilterAbsensi.hadir => StatusKehadiranHarian.hadir.label,
    _FilterAbsensi.izin => StatusKehadiranHarian.izin.label,
    _FilterAbsensi.sakit => StatusKehadiranHarian.sakit.label,
  };

  StatusKehadiranHarian? get status => switch (this) {
    _FilterAbsensi.semua => null,
    _FilterAbsensi.hadir => StatusKehadiranHarian.hadir,
    _FilterAbsensi.izin => StatusKehadiranHarian.izin,
    _FilterAbsensi.sakit => StatusKehadiranHarian.sakit,
  };
}

// Warna & ikon per status absensi harian — selaras legenda kartu
// Kehadiran (hadir = emerald, izin = sage, sakit = gold redup).
// Di mode gelap dipakai varian terang: warna pekat/redup di atas
// latar gelap alpha rendah nyaris tak terbaca.
Color _warnaStatusHarian(StatusKehadiranHarian status, {bool isDark = false}) =>
    switch (status) {
      StatusKehadiranHarian.hadir =>
        isDark ? AppColors.successLight : AppColors.primary,
      StatusKehadiranHarian.izin =>
        isDark ? _AkademikColors.sageIzinLight : _AkademikColors.sageIzin,
      StatusKehadiranHarian.sakit =>
        isDark ? _AkademikColors.goldLight : _AkademikColors.mutedGoldSakit,
    };

Color _bgStatusHarian(StatusKehadiranHarian status) => switch (status) {
  StatusKehadiranHarian.hadir => AppColors.successBg,
  StatusKehadiranHarian.izin => _AkademikColors.sageIzinBg,
  StatusKehadiranHarian.sakit => AppColors.warningBg,
};

IconData _ikonStatusHarian(StatusKehadiranHarian status) => switch (status) {
  StatusKehadiranHarian.hadir => Icons.check,
  StatusKehadiranHarian.izin => Icons.assignment_outlined,
  StatusKehadiranHarian.sakit => Icons.healing_outlined,
};

/// Buka halaman detail absensi per tanggal satu mata pelajaran.
/// Jadwal hariannya (jam/guru/ruang) dicari dari [jadwalContoh];
/// null bila mapel tidak ada di jadwal.
void _bukaDetailKehadiranMapel(BuildContext context, KehadiranMapel item) {
  JadwalPelajaran? jadwal;
  for (final j in jadwalContoh) {
    if (j.mapel == item.mapel) jadwal = j;
  }
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => _DetailAbsensiMapelScreen(item: item, jadwal: jadwal),
    ),
  );
}

/// Halaman detail absensi satu mata pelajaran: ringkasan hadir/izin/
/// sakit bulan ini, filter status, lalu daftar tanggal per pertemuan
/// ([KehadiranMapel.riwayat]) urut dari tanggal paling awal.
class _DetailAbsensiMapelScreen extends StatefulWidget {
  const _DetailAbsensiMapelScreen({required this.item, this.jadwal});

  final KehadiranMapel item;

  /// Jadwal pelajaran mapel ini; null bila tidak ditemukan di jadwal.
  final JadwalPelajaran? jadwal;

  @override
  State<_DetailAbsensiMapelScreen> createState() =>
      _DetailAbsensiMapelScreenState();
}

class _DetailAbsensiMapelScreenState extends State<_DetailAbsensiMapelScreen> {
  _FilterAbsensi _filter = _FilterAbsensi.semua;

  KehadiranMapel get _item => widget.item;

  List<AbsensiHarian> get _terfilter {
    final status = _filter.status;
    if (status == null) return _item.riwayat;
    return _item.riwayat.where((a) => a.status == status).toList();
  }

  int _jumlah(_FilterAbsensi filter) {
    final status = filter.status;
    if (status == null) return _item.totalPertemuan;
    return _item.riwayat.where((a) => a.status == status).length;
  }

  int _jumlahStatus(StatusKehadiranHarian status) =>
      _item.riwayat.where((a) => a.status == status).length;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final jadwal = widget.jadwal;
    final items = _terfilter;

    return Scaffold(
      appBar: AppBar(title: Text('Absensi ${_item.mapel}')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.cardLargePadding),
                decoration: BoxDecoration(
                  gradient: AppColors.gradientSantri,
                  borderRadius: BorderRadius.circular(AppRadius.large),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryDeep.withValues(alpha: 0.25),
                      blurRadius: 24,
                      spreadRadius: -8,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.20),
                            ),
                          ),
                          child: const Icon(
                            Icons.fact_check_outlined,
                            color: AppColors.lime,
                            size: 23,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.itemGap),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _item.mapel,
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(color: Colors.white),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                jadwal == null
                                    ? 'Kehadiran bulan ini'
                                    : '${jadwal.jam} • ${jadwal.ruang}'
                                          ' • ${jadwal.guru}',
                                style: const TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.cardPadding),
                    Row(
                      children: [
                        for (
                          var i = 0;
                          i < StatusKehadiranHarian.values.length;
                          i++
                        ) ...[
                          if (i > 0) const SizedBox(width: AppSpacing.smallGap),
                          Expanded(
                            child: _RingkasanJumlahHarian(
                              label: StatusKehadiranHarian.values[i].label,
                              jumlah: _jumlahStatus(
                                StatusKehadiranHarian.values[i],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.cardPadding),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final filter in _FilterAbsensi.values)
                      Padding(
                        padding: const EdgeInsets.only(
                          right: AppSpacing.smallGap,
                        ),
                        child: ChoiceChip(
                          label: Text('${filter.label} (${_jumlah(filter)})'),
                          selected: _filter == filter,
                          showCheckmark: false,
                          onSelected: (_) => setState(() => _filter = filter),
                          selectedColor: AppColors.primary,
                          side: BorderSide(
                            color: _filter == filter
                                ? Colors.transparent
                                : Theme.of(context).colorScheme.outlineVariant,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          labelStyle: TextStyle(
                            color: _filter == filter
                                ? Colors.white
                                : (isDark ? Colors.white : AppColors.textDark),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.cardPadding),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Column(
                    children: [
                      Icon(
                        Icons.receipt_long_outlined,
                        size: 48,
                        color: mutedTextColor(context),
                      ),
                      const SizedBox(height: AppSpacing.itemGap),
                      Text(
                        _item.riwayat.isEmpty
                            ? 'Belum ada data absensi bulan ini'
                            : 'Tidak ada absensi '
                                  '${_filter.label.toLowerCase()} bulan ini',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else
                Card(
                  margin: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (var i = 0; i < items.length; i++) ...[
                        _BarisAbsensiHarian(
                          absensi: items[i],
                          mapel: _item.mapel,
                          jam: jadwal?.jam,
                        ),
                        if (i != items.length - 1)
                          Divider(
                            height: 1,
                            indent: 72,
                            color: Theme.of(context).colorScheme.outlineVariant,
                          ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kotak ringkasan satu status (Hadir/Izin/Sakit) di header detail.
class _RingkasanJumlahHarian extends StatelessWidget {
  const _RingkasanJumlahHarian({required this.label, required this.jumlah});

  final String label;
  final int jumlah;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.20)),
      ),
      child: Column(
        children: [
          Text(
            '$jumlah',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}

/// Satu baris absensi per tanggal: ikon status, tanggal & mapel/jam,
/// serta label status di kanan.
class _BarisAbsensiHarian extends StatelessWidget {
  const _BarisAbsensiHarian({
    required this.absensi,
    required this.mapel,
    this.jam,
  });

  final AbsensiHarian absensi;
  final String mapel;
  final String? jam;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final status = absensi.status;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.cardPadding,
        vertical: AppSpacing.itemGap,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isDark
                  ? _warnaStatusHarian(
                      status,
                      isDark: true,
                    ).withValues(alpha: 0.18)
                  : _bgStatusHarian(status),
              borderRadius: BorderRadius.circular(AppRadius.medium),
            ),
            child: Icon(
              _ikonStatusHarian(status),
              color: _warnaStatusHarian(status, isDark: isDark),
            ),
          ),
          const SizedBox(width: AppSpacing.itemGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  absensi.tanggal,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  jam == null ? mapel : '$mapel • $jam',
                  style: TextStyle(color: mutedTextColor(context)),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.itemGap),
          SoftTag(
            label: status.label,
            backgroundColor: _bgStatusHarian(status),
            textColor: _warnaStatusHarian(status, isDark: isDark),
          ),
        ],
      ),
    );
  }
}

/// Bagian Nilai terakhir: Coming Soon. Fitur Nilai/Rapor lengkap
/// belum tersedia, jadi di posisi nilai terakhir hanya tampil kartu
/// penanda ini (bukan daftar nilai). Coming Soon HANYA untuk Nilai —
/// Pembayaran, Jadwal, dan Kehadiran bukan Coming Soon.
class _ComingSoonNilai extends StatelessWidget {
  const _ComingSoonNilai();

  static const _fitur = <(String, String, String)>[
    (
      _reportSvg,
      'Rapor & hasil ujian',
      'Nilai lengkap per semester langsung dari pondok',
    ),
  ];

  void _ingatkan(BuildContext context) {
    AppToast.success(
      context,
      title: 'Siap, tercatat!',
      message: 'Kami akan kabari saat fitur nilai tersedia.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _AkademikSectionHeader(
          svg: _nilaiSvg,
          title: 'Nilai terakhir',
          trailing: SoftTag(label: 'Segera hadir'),
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Container(
            decoration: const BoxDecoration(gradient: AppColors.gradientSantri),
            child: Stack(
              children: [
                // Ornamen geometris Islami subtle + lengkung gold di kanan.
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(painter: _OrnamenGeometrisPainter()),
                  ),
                ),
                Positioned(
                  top: -46,
                  right: -34,
                  child: Container(
                    width: 190,
                    height: 190,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _AkademikColors.gold.withValues(alpha: 0.45),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: -20,
                  right: -8,
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _AkademikColors.gold.withValues(alpha: 0.22),
                        width: 1.2,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'COMING SOON',
                        style: TextStyle(
                          color: _AkademikColors.gold,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Nilai & Rapor Segera Hadir',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(color: Colors.white, height: 1.15),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Rapor dan hasil ujian lengkap sedang kami siapkan '
                        'dan akan terhubung langsung dengan data pondok. '
                        'Terima kasih sudah menunggu.',
                        style: TextStyle(color: Colors.white70, height: 1.45),
                      ),
                      const SizedBox(height: AppSpacing.cardPadding),
                      for (var i = 0; i < _fitur.length; i++) ...[
                        if (i > 0) const SizedBox(height: AppSpacing.smallGap),
                        _FiturComingSoon(
                          icon: _fitur[i].$1,
                          judul: _fitur[i].$2,
                          subjudul: _fitur[i].$3,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.cardPadding),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: FilledButton.icon(
                          onPressed: () => _ingatkan(context),
                          icon: const Icon(
                            Icons.notifications_active_outlined,
                            size: 17,
                          ),
                          label: const Text('Ingatkan Saya'),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.limeAccent,
                            foregroundColor: AppColors.deepGreen,
                            minimumSize: const Size(0, 48),
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Ornamen geometris subtle untuk banner Nilai: kisi belah ketupat
/// berputar tipis di seluruh permukaan (alpha sangat rendah), tanpa
/// siluet masjid.
class _OrnamenGeometrisPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.055)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    const step = 34.0;
    final r = step * 0.52;
    for (double x = -step; x < size.width + step; x += step) {
      for (double y = -step; y < size.height + step; y += step) {
        final cx = x + ((y / step).round().isEven ? 0 : step / 2);
        final path = Path()
          ..moveTo(cx, y - r)
          ..lineTo(cx + r, y)
          ..lineTo(cx, y + r)
          ..lineTo(cx - r, y)
          ..close();
        canvas.drawPath(path, paint);
      }
    }
    final dot = Paint()..color = Colors.white.withValues(alpha: 0.07);
    for (double x = step / 2; x < size.width; x += step) {
      for (double y = step / 2; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 1.6, dot);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Satu fitur yang akan datang di kartu [_ComingSoonNilai]:
/// baris ikon + teks.
class _FiturComingSoon extends StatelessWidget {
  const _FiturComingSoon({
    required this.icon,
    required this.judul,
    required this.subjudul,
  });

  final String icon;
  final String judul;
  final String subjudul;

  @override
  Widget build(BuildContext context) {
    // Aset sudah memiliki background pastel sendiri (tile coral).
    final kotakIkon = SvgPicture.asset(
      icon,
      width: 40,
      height: 40,
      fit: BoxFit.contain,
    );
    final teks = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          judul,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subjudul,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
            height: 1.35,
          ),
        ),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Row(
        children: [
          kotakIkon,
          const SizedBox(width: AppSpacing.itemGap),
          Expanded(child: teks),
        ],
      ),
    );
  }
}
