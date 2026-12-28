import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_svg/flutter_svg.dart';

import '../app/app_theme.dart';
import '../data/dummy_data.dart';
import '../widgets/app_toast.dart';
import '../widgets/common_widgets.dart';

/// Cara membayar tagihan: transfer Bank Al-Amien atau Cash/tunai.
/// Pembayaran tidak memakai QR code.
enum MetodePembayaran { bankAlAmien, cash }

extension MetodePembayaranLabel on MetodePembayaran {
  String get label => switch (this) {
    MetodePembayaran.bankAlAmien => 'Bank Al-Amien',
    MetodePembayaran.cash => 'Cash (Tunai)',
  };
}

/// Ilustrasi folder kategori (SVG final transparan, dipakai apa adanya
/// tanpa modifikasi): Akademik emerald dan Dapur amber/gold.
/// Kedua SVG berbagi viewBox & badan folder yang sama (320×300)
/// sehingga ukuran visual dan garis dasarnya sejajar.
const _folderAkademikAsset = 'assets/images/folder_akademik_v6.svg';
const _folderDapurAsset = 'assets/images/folder_dapur_v4.svg';

/// Kode Virtual Account (VA) contoh untuk satu transaksi pembayaran
/// via Bank Al-Amien: 16 digit = kode bank contoh (8801) + NIS santri
/// (7 digit) + 4 digit hash dari tagihan terpilih & total + 1 digit
/// checksum. Deterministik — pilihan tagihan yang sama menghasilkan
/// kode yang sama, pilihan berbeda menghasilkan kode berbeda.
///
/// TODO: ganti dengan kode VA resmi dari backend/api pembayaran saat
/// tersedia; format 16 digit ini hanya placeholder tampilan.
String _kodeVaContoh(List<Tagihan> terpilih, int total) {
  final nisDigit = santriContoh.nis.replaceAll(RegExp(r'\D'), '');
  final nis7 = nisDigit.length >= 7
      ? nisDigit.substring(nisDigit.length - 7)
      : nisDigit.padLeft(7, '0');
  final kunci = '${terpilih.map((t) => t.id).join(',')}|$total';
  var hash = 0;
  for (final unit in kunci.codeUnits) {
    hash = (hash * 31 + unit) % 10000;
  }
  final dasar = '8801$nis7${hash.toString().padLeft(4, '0')}';
  final checksum = dasar.codeUnits.fold<int>(0, (sum, u) => sum + u - 48) % 10;
  return '$dasar$checksum';
}

/// Kelompokkan kode VA per 4 digit agar mudah dibaca/disalin,
/// mis. "8801 2024 0012 3456".
String _formatKodeVa(String va) {
  final kelompok = <String>[
    for (var i = 0; i < va.length; i += 4)
      va.substring(i, i + 4 > va.length ? va.length : i + 4),
  ];
  return kelompok.join(' ');
}

/// Alur pembayaran dua tahap:
/// 1. Pilih kategori — hanya **Akademik** atau **Dapur** yang ditawarkan.
/// 2. Muncul tagihan yang belum dibayar dari kategori terpilih, lalu
///    cara bayar (Bank Al-Amien / Cash), instruksinya, dan tombol
///    **Bayar Sekarang** yang membuka dialog konfirmasi. Penyelesaian
///    pembayaran sesudahnya tetap manual sesuai instruksi metode
///    terpilih (belum ada backend yang menandai tagihan lunas).
///
/// Saat satu kategori terpilih, folder kategori lainnya **disingkirkan
/// dari layout** (bukan hanya diredupkan) sehingga hanya folder terpilih
/// yang tampil. Tombol **Kembali** keluar dari kategori itu dan kedua
/// folder pilihan tampil lagi.
class PaymentScreen extends StatefulWidget {
  const PaymentScreen({
    super.key,
    required this.onGoToHistory,
    this.kategoriAwal,
    this.permintaanKategori = 0,
  });

  final VoidCallback onGoToHistory;

  /// Kategori yang langsung dipilih saat halaman dibuka dari pintasan
  /// (mis. tombol bayar di halaman Akademik). Null = belum memilih.
  final KategoriTagihan? kategoriAwal;

  /// Berubah setiap pintasan kategori ditekan, agar kategori terpilih
  /// di sini ikut berganti meski halaman ini sudah hidup di IndexedStack.
  final int permintaanKategori;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  KategoriTagihan? _kategori;
  final Set<String> _terpilih = {};
  MetodePembayaran _metode = MetodePembayaran.bankAlAmien;

  @override
  void initState() {
    super.initState();
    final awal = widget.kategoriAwal;
    if (awal != null) _terapkanKategori(awal);
  }

  @override
  void didUpdateWidget(PaymentScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.permintaanKategori != oldWidget.permintaanKategori) {
      final kategori = widget.kategoriAwal;
      if (kategori != null) {
        setState(() => _terapkanKategori(kategori));
      }
    }
  }

  /// Tagihan yang belum dibayar untuk satu kategori.
  List<Tagihan> _tagihanUntuk(KategoriTagihan kategori) =>
      tagihanContoh.where((t) => t.kategori == kategori).toList();

  /// Pilih kategori dan mulai dengan tagihan pertamanya tercentang.
  void _terapkanKategori(KategoriTagihan kategori) {
    _kategori = kategori;
    final daftar = _tagihanUntuk(kategori);
    _terpilih
      ..clear()
      ..addAll(daftar.isEmpty ? const <String>{} : {daftar.first.id});
  }

  void _pilihKategori(KategoriTagihan kategori) =>
      setState(() => _terapkanKategori(kategori));

  /// Keluar dari kategori terpilih: pilihan folder Akademik & Dapur
  /// tampil lagi.
  void _keluarKePilihan() => setState(() {
    _kategori = null;
    _terpilih.clear();
  });

  /// Folder satu kategori; aset & badge jumlah tagihannya mengikuti
  /// kategori tersebut.
  _FolderKategori _folderKategori(
    KategoriTagihan kategori, {
    required bool terpilih,
    required bool adaKategoriTerpilih,
    required VoidCallback onTap,
  }) => _FolderKategori(
    asset: kategori == KategoriTagihan.akademik
        ? _folderAkademikAsset
        : _folderDapurAsset,
    judul: kategori.label,
    jumlahTagihan: _tagihanUntuk(kategori).length,
    terpilih: terpilih,
    adaKategoriTerpilih: adaKategoriTerpilih,
    onTap: onTap,
  );

  /// Tagihan yang sedang tercentang untuk dibayar.
  List<Tagihan> get _tagihanTerpilih =>
      tagihanContoh.where((t) => _terpilih.contains(t.id)).toList();

  int get _totalTerpilih => tagihanContoh
      .where((t) => _terpilih.contains(t.id))
      .fold(0, (sum, t) => sum + t.nominal);

  /// Tombol Bayar Sekarang: minta konfirmasi dulu (tagihan terpilih,
  /// total, metode, dan kode VA untuk Bank Al-Amien) agar tidak salah
  /// bayar; setelah dikonfirmasi, tampilkan toast pengingat langkah
  /// penyelesaian sesuai metode. Belum menandai tagihan lunas — itu
  /// menunggu backend.
  Future<void> _konfirmasiBayar() async {
    final terpilih = _tagihanTerpilih;
    if (terpilih.isEmpty) return;
    final total = _totalTerpilih;
    final metode = _metode;
    // Kode VA hanya untuk transfer Bank Al-Amien; Cash dibayar tunai
    // di kantor bendahara (string kosong = tidak ada VA).
    final kodeVa = metode == MetodePembayaran.bankAlAmien
        ? _kodeVaContoh(terpilih, total)
        : '';

    final ya = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        // Kedua tombol sama lebar (Expanded) dan tinggi (48), sama
        // seperti dialog konfirmasi keluar: Batal = outline, Bayar = filled.
        final tombolBatal = OutlinedButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            side: BorderSide(color: AppColors.secondary.withValues(alpha: 0.4)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(
              fontFamily: appFontFamily,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: const Text('Batal'),
        );
        final tombolBayar = FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(
              fontFamily: appFontFamily,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: const Text('Bayar'),
        );
        return AlertDialog(
          title: const Text('Konfirmasi pembayaran'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < terpilih.length; i++) ...[
                if (i > 0) const SizedBox(height: 4),
                Text(
                  '• ${terpilih[i].label} — ${formatRupiah(terpilih[i].nominal)}',
                ),
              ],
              const SizedBox(height: 12),
              Text(
                'Total ${formatRupiah(total)} via ${metode.label}.',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              // Kode VA langsung muncul begitu Bayar Sekarang ditekan
              // (hanya untuk Bank Al-Amien), lengkap dengan tombol salin.
              if (kodeVa.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      dialogContext,
                    ).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(dialogContext).colorScheme.outlineVariant,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Kode Virtual Account (VA)',
                              style: TextStyle(
                                fontSize: 12,
                                color: mutedTextColor(dialogContext),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _formatKodeVa(kodeVa),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Kode VA contoh — nomor resmi menyusul '
                              'dari pondok.',
                              style: TextStyle(
                                fontSize: 12,
                                color: mutedTextColor(dialogContext),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Salin kode VA',
                        icon: const Icon(Icons.copy_outlined),
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: kodeVa));
                          if (!dialogContext.mounted) return;
                          AppToast.success(
                            dialogContext,
                            title: 'Kode VA disalin',
                            message: _formatKodeVa(kodeVa),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
              if (kodeVa.isEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Pembayaran Cash tidak memakai kode VA — bayar tunai '
                  'di kantor bendahara pondok.',
                  style: TextStyle(color: mutedTextColor(dialogContext)),
                ),
              ],
              const SizedBox(height: 8),
              const Text(
                'Lanjutkan sesuai instruksi pembayaran untuk '
                'menyelesaikan pembayaran Anda.',
              ),
            ],
          ),
          actions: [
            Row(
              children: [
                Expanded(child: tombolBatal),
                const SizedBox(width: 12),
                Expanded(child: tombolBayar),
              ],
            ),
          ],
        );
      },
    );
    if (ya != true || !mounted) return;

    final pesan = switch (metode) {
      MetodePembayaran.bankAlAmien =>
        'Transfer ${formatRupiah(total)} memakai kode VA Bank '
            'Al-Amien, lalu simpan bukti transfernya.',
      MetodePembayaran.cash =>
        'Datang ke kantor bendahara pondok dan bayar tunai '
            '${formatRupiah(total)}.',
    };
    AppToast.success(
      context,
      title: 'Siap bayar via ${metode.label}',
      message: pesan,
    );
  }

  void _toggle(Tagihan tagihan, bool? value) {
    setState(() {
      if (value ?? false) {
        _terpilih.add(tagihan.id);
      } else {
        _terpilih.remove(tagihan.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final kategori = _kategori;
    final tagihanKategori = kategori == null
        ? const <Tagihan>[]
        : _tagihanUntuk(kategori);
    return LayoutBuilder(
      builder: (context, constraints) {
        final lebar = constraints.maxWidth;
        final paddingHalaman = lebar >= AppBreakpoints.tablet
            ? AppSpacing.pagePaddingTablet
            : AppSpacing.pagePaddingMobile;
        // Area folder dibatasi agar ilustrasi tidak membesar berlebih
        // di tablet/desktop (lebar konten keseluruhan sudah dibatasi
        // MainShell, tetapi folder tetap diberi plafon sendiri).
        final tersedia = lebar - paddingHalaman * 2;
        final lebarAreaFolder = tersedia > 560 ? 560.0 : tersedia;

        return ListView(
          padding: EdgeInsets.fromLTRB(paddingHalaman, 8, paddingHalaman, 32),
          children: [
            Text(
              'Kelola pembayaran santri dengan mudah.',
              style: TextStyle(fontSize: 15, color: mutedTextColor(context)),
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            // Folder ilustrasi: sebelum memilih, Akademik (kiri) dan
            // Dapur (kanan) berjajar. Setelah satu kategori dipilih,
            // folder kategori lain disingkirkan dari layout — hanya
            // folder terpilih yang tampil sendiri di tengah dengan
            // lebar satu folder. Kembali (di bawah) memunculkan lagi
            // kedua folder. Tanpa card/radio — folder adalah objeknya.
            Center(
              child: AnimatedSize(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: kategori == null
                        ? lebarAreaFolder
                        : (lebarAreaFolder > AppSpacing.itemGap
                              ? (lebarAreaFolder - AppSpacing.itemGap) / 2
                              : lebarAreaFolder / 2),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (kategori == null ||
                          kategori == KategoriTagihan.akademik)
                        Expanded(
                          child: _folderKategori(
                            KategoriTagihan.akademik,
                            terpilih: kategori == KategoriTagihan.akademik,
                            adaKategoriTerpilih: kategori != null,
                            // Folder yang sedang tampil sendiri tidak
                            // mengulang pilihan (agar centang tagihan
                            // tidak ter-reset); keluarnya lewat Kembali.
                            onTap: kategori == KategoriTagihan.akademik
                                ? () {}
                                : () =>
                                      _pilihKategori(KategoriTagihan.akademik),
                          ),
                        ),
                      if (kategori == null)
                        const SizedBox(width: AppSpacing.itemGap),
                      if (kategori == null || kategori == KategoriTagihan.dapur)
                        Expanded(
                          child: _folderKategori(
                            KategoriTagihan.dapur,
                            terpilih: kategori == KategoriTagihan.dapur,
                            adaKategoriTerpilih: kategori != null,
                            onTap: kategori == KategoriTagihan.dapur
                                ? () {}
                                : () => _pilihKategori(KategoriTagihan.dapur),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.cardPadding),
            // Petunjuk sebelum memilih; rincian tagihan existing sesudah
            // kategori dipilih. AnimatedSwitcher memberi fade + slide-up,
            // AnimatedSize menganimasikan perubahan tinggi layout, semua
            // sebagai bagian halaman yang bisa di-scroll (bukan dialog).
            AnimatedSize(
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 320),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                layoutBuilder: (currentChild, previousChildren) => Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    ...previousChildren,
                    if (currentChild != null) currentChild,
                  ],
                ),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.035),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: kategori == null
                    ? const _PetunjukPilihFolder(key: ValueKey('petunjuk'))
                    : Column(
                        key: ValueKey('rincian-${kategori.name}'),
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: SectionTitle(
                                  icon: Icons.receipt_long_outlined,
                                  title:
                                      'Tagihan ${kategori.label} belum dibayar',
                                ),
                              ),
                              TextButton.icon(
                                onPressed: _keluarKePilihan,
                                icon: const Icon(Icons.arrow_back, size: 18),
                                label: const Text('Kembali'),
                              ),
                            ],
                          ),
                          Card(
                            margin: EdgeInsets.zero,
                            child: Column(
                              children: [
                                for (
                                  var i = 0;
                                  i < tagihanKategori.length;
                                  i++
                                ) ...[
                                  CheckboxListTile(
                                    value: _terpilih.contains(
                                      tagihanKategori[i].id,
                                    ),
                                    onChanged: (v) =>
                                        _toggle(tagihanKategori[i], v),
                                    activeColor: AppColors.primary,
                                    checkColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    title: Text(
                                      tagihanKategori[i].label,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: Text(
                                      'Jatuh tempo ${tagihanKategori[i].jatuhTempo}',
                                      style: TextStyle(
                                        color: mutedTextColor(context),
                                      ),
                                    ),
                                    secondary: Text(
                                      formatRupiah(tagihanKategori[i].nominal),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: isDark
                                            ? AppColors.primary
                                            : AppColors.primaryDark,
                                      ),
                                    ),
                                  ),
                                  if (i != tagihanKategori.length - 1)
                                    const Divider(height: 1),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          const SectionTitle(
                            icon: Icons.payments_outlined,
                            title: 'Cara pembayaran',
                          ),
                          _KartuPilihan(
                            icon: Icons.account_balance_outlined,
                            judul: 'Bank Al-Amien',
                            subjudul: 'Transfer ke rekening pondok',
                            terpilih: _metode == MetodePembayaran.bankAlAmien,
                            onTap: () => setState(
                              () => _metode = MetodePembayaran.bankAlAmien,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.itemGap),
                          _KartuPilihan(
                            icon: Icons.money_outlined,
                            judul: 'Cash (Tunai)',
                            subjudul:
                                'Bayar tunai langsung di kantor bendahara pondok',
                            terpilih: _metode == MetodePembayaran.cash,
                            onTap: () =>
                                setState(() => _metode = MetodePembayaran.cash),
                          ),
                          const SizedBox(height: AppSpacing.cardPadding),
                          _TotalDanInstruksi(
                            total: _totalTerpilih,
                            metode: _metode,
                            onBayar: _konfirmasiBayar,
                            onLihatHistory: widget.onGoToHistory,
                          ),
                        ],
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _KartuPilihan extends StatelessWidget {
  const _KartuPilihan({
    required this.icon,
    required this.judul,
    required this.subjudul,
    required this.terpilih,
    required this.onTap,
  });

  final IconData icon;
  final String judul;
  final String subjudul;
  final bool terpilih;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: terpilih
                ? (isDark
                      ? AppColors.primary.withValues(alpha: 0.14)
                      : AppColors.primaryLight)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(
              color: terpilih ? AppColors.primary : scheme.outlineVariant,
              width: terpilih ? 1.5 : 1,
            ),
          ),
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: terpilih ? AppColors.gradientPrimary : null,
                  color: terpilih
                      ? null
                      : AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  size: 21,
                  color: terpilih ? Colors.white : mutedTextColor(context),
                ),
              ),
              const SizedBox(width: AppSpacing.itemGap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      judul,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subjudul,
                      style: TextStyle(color: mutedTextColor(context)),
                    ),
                  ],
                ),
              ),
              _CheckBadge(terpilih: terpilih),
            ],
          ),
        ),
      ),
    );
  }
}

/// Badge centang kecil saat kartu terpilih; lingkaran kosong saat tidak.
class _CheckBadge extends StatelessWidget {
  const _CheckBadge({required this.terpilih});

  final bool terpilih;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: terpilih ? AppColors.gradientPrimary : null,
        border: Border.all(
          color: terpilih ? Colors.transparent : mutedTextColor(context),
          width: 1.5,
        ),
      ),
      child: terpilih
          ? const Icon(Icons.check, size: 15, color: Colors.white)
          : null,
    );
  }
}

/// Petunjuk di bawah folder sebelum kategori dipilih; digantikan
/// rincian tagihan (AnimatedSwitcher) begitu kategori terpilih.
class _PetunjukPilihFolder extends StatelessWidget {
  const _PetunjukPilihFolder({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.tinyGap),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.touch_app_outlined,
            size: 18,
            color: isDark ? AppColors.primary : AppColors.primaryDark,
          ),
          const SizedBox(width: AppSpacing.smallGap),
          Flexible(
            child: Text(
              'Pilih folder untuk melihat rincian tagihan.',
              textAlign: TextAlign.center,
              style: TextStyle(color: mutedTextColor(context)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Folder kategori sebagai objek ilustrasi yang berdiri sendiri —
/// tanpa card pembungkus, radio, atau checkbox. Interaksinya:
/// tekan singkat menyusut (0.95), terpilih membesar (1.08) dan
/// terangkat ~5px dengan label emerald bold. Folder ini hanya
/// dirender saat belum ada kategori dipilih (bersama folder lain)
/// atau saat kategorinya sendiri yang terpilih — folder kategori
/// lain disingkirkan dari layout, bukan diredupkan.
class _FolderKategori extends StatefulWidget {
  const _FolderKategori({
    required this.asset,
    required this.judul,
    required this.jumlahTagihan,
    required this.terpilih,
    required this.adaKategoriTerpilih,
    required this.onTap,
  });

  /// Aset SVG folder final (dirender apa adanya, tidak diubah).
  final String asset;
  final String judul;

  /// Jumlah tagihan belum dibayar kategori ini (untuk badge).
  final int jumlahTagihan;
  final bool terpilih;

  /// Ada kategori (lain) yang sedang terpilih.
  final bool adaKategoriTerpilih;
  final VoidCallback onTap;

  @override
  State<_FolderKategori> createState() => _FolderKategoriState();
}

class _FolderKategoriState extends State<_FolderKategori> {
  bool _ditekan = false;

  /// Rasio aspek viewBox kedua SVG folder (320x300) agar proporsinya
  /// utuh dan kedua folder sejajar (tinggi & garis dasar sama).
  static const _rasioAset = 320 / 300;
  static const _durasiPindah = Duration(milliseconds: 280);
  static const _kurva = Curves.easeOutCubic;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final terpilih = widget.terpilih;
    final redup = !terpilih && widget.adaKategoriTerpilih;
    final labelNormal = Theme.of(context).colorScheme.onSurface;
    final labelTerpilih = isDark ? AppColors.success : AppColors.primaryDark;

    return Semantics(
      button: true,
      selected: terpilih,
      label: widget.judul,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onTapDown: (_) => setState(() => _ditekan = true),
          onTapUp: (_) => setState(() => _ditekan = false),
          onTapCancel: () => setState(() => _ditekan = false),
          child: Padding(
            // Ruang ekstra di dalam sel agar scale 1.08 tidak
            // bertabrakan dengan folder sebelah atau terpotong badge.
            padding: const EdgeInsets.fromLTRB(6, 12, 6, 6),
            child: AnimatedOpacity(
              opacity: redup ? 0.8 : 1.0,
              duration: _durasiPindah,
              curve: _kurva,
              child: AnimatedSlide(
                // -0.035 x tinggi folder ~ -5 logical px.
                offset: Offset(0, terpilih ? -0.035 : 0),
                duration: _durasiPindah,
                curve: _kurva,
                child: AnimatedScale(
                  scale: _ditekan ? 0.95 : (terpilih ? 1.08 : 1.0),
                  duration: _ditekan
                      ? const Duration(milliseconds: 120)
                      : _durasiPindah,
                  curve: _kurva,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final lebarIlustrasi = constraints.maxWidth;
                          final mentahBadge = lebarIlustrasi * 0.17;
                          final ukuranBadge = mentahBadge < 24
                              ? 24.0
                              : (mentahBadge > 34 ? 34.0 : mentahBadge);
                          final mentahLabel = lebarIlustrasi * 0.105;
                          final ukuranLabel = mentahLabel < 15
                              ? 15.0
                              : (mentahLabel > 20 ? 20.0 : mentahLabel);
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  AspectRatio(
                                    aspectRatio: _rasioAset,
                                    child: SvgPicture.asset(
                                      widget.asset,
                                      fit: BoxFit.contain,
                                      semanticsLabel: widget.judul,
                                    ),
                                  ),
                                  if (widget.jumlahTagihan > 0)
                                    Positioned(
                                      top: lebarIlustrasi * 0.03,
                                      right: lebarIlustrasi * 0.03,
                                      child: _BadgeTagihan(
                                        jumlah: widget.jumlahTagihan,
                                        ukuran: ukuranBadge,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              // Soft shadow tanah di dasar folder:
                              // pil tipis & blur lebar agar menyatu
                              // natural (bukan garis abu-abu tegas);
                              // sedikit lebih tegas saat terpilih.
                              FractionallySizedBox(
                                widthFactor: 0.58,
                                child: AnimatedContainer(
                                  duration: _durasiPindah,
                                  curve: _kurva,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(
                                      alpha: terpilih ? 0.10 : 0.05,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.pill,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: terpilih ? 0.10 : 0.05,
                                        ),
                                        blurRadius: terpilih ? 14 : 10,
                                        spreadRadius: -3,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.smallGap),
                              AnimatedDefaultTextStyle(
                                duration: _durasiPindah,
                                curve: _kurva,
                                style: TextStyle(
                                  fontSize: ukuranLabel,
                                  fontWeight: terpilih
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  color: terpilih ? labelTerpilih : labelNormal,
                                ),
                                child: Text(
                                  widget.judul,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Badge lingkaran jumlah tagihan belum dibayar di sudut kanan atas
/// ilustrasi folder: merah tegas sebagai aksen, angka putih semibold,
/// border putih tipis, dan soft shadow ringan.
class _BadgeTagihan extends StatelessWidget {
  const _BadgeTagihan({required this.jumlah, required this.ukuran});

  final int jumlah;
  final double ukuran;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minWidth: ukuran, minHeight: ukuran),
      padding: EdgeInsets.symmetric(horizontal: ukuran * 0.18),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.error,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.error.withValues(alpha: 0.35),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        jumlah > 9 ? '9+' : '$jumlah',
        style: TextStyle(
          color: Colors.white,
          fontSize: ukuran * 0.45,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
    );
  }
}

class _TotalDanInstruksi extends StatelessWidget {
  const _TotalDanInstruksi({
    required this.total,
    required this.metode,
    required this.onBayar,
    required this.onLihatHistory,
  });

  final int total;
  final MetodePembayaran metode;

  /// Aksi tombol Bayar Sekarang (dialog konfirmasi di parent).
  final VoidCallback onBayar;
  final VoidCallback onLihatHistory;

  @override
  Widget build(BuildContext context) {
    return Container(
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total pembayaran',
                      style: TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: AppSpacing.tinyGap),
                    Text(
                      formatRupiah(total),
                      style: Theme.of(
                        context,
                      ).textTheme.headlineMedium?.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.itemGap),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.20),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 15,
                      color: AppColors.lime,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      metode.label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.cardPadding),
          if (total == 0)
            const Text(
              'Pilih minimal satu tagihan untuk melihat cara bayarnya.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            )
          else
            _Instruksi(metode: metode, total: total),
          const SizedBox(height: AppSpacing.cardPadding),
          // Menu bayar: tombol utama full-width di kartu total.
          // Nonaktif selama belum ada tagihan yang tercentang/total 0.
          FilledButton.icon(
            onPressed: total == 0 ? null : onBayar,
            icon: const Icon(Icons.payments_outlined, size: 18),
            label: const Text('Bayar Sekarang'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.limeAccent,
              foregroundColor: AppColors.deepGreen,
              disabledBackgroundColor: Colors.white.withValues(alpha: 0.18),
              disabledForegroundColor: Colors.white.withValues(alpha: 0.55),
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              textStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.smallGap),
          Align(
            alignment: Alignment.center,
            child: TextButton(
              onPressed: onLihatHistory,
              style: TextButton.styleFrom(foregroundColor: AppColors.lime),
              child: const Text('Sudah bayar? Lihat History'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Instruksi extends StatelessWidget {
  const _Instruksi({required this.metode, required this.total});

  final MetodePembayaran metode;
  final int total;

  @override
  Widget build(BuildContext context) {
    final langkah = switch (metode) {
      MetodePembayaran.bankAlAmien => [
        'Transfer ${formatRupiah(total)} memakai kode Virtual Account '
            '(VA) Bank Al-Amien yang tampil saat menekan Bayar '
            'Sekarang (kode resmi menyusul dari pondok).',
        'Simpan bukti transfer Anda.',
        'Tunjukkan bukti transfer ke petugas bila diminta.',
      ],
      MetodePembayaran.cash => [
        'Datang langsung ke kantor bendahara pondok.',
        'Sebutkan nama santri dan NIS: ${santriContoh.nama} '
            '(NIS ${santriContoh.nis}).',
        'Bayar tunai sebesar ${formatRupiah(total)} dan minta tanda terima.',
      ],
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            metode == MetodePembayaran.bankAlAmien
                ? 'Cara bayar via Bank Al-Amien'
                : 'Cara bayar Cash (Tunai)',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.lime,
            ),
          ),
          const SizedBox(height: AppSpacing.itemGap),
          for (var i = 0; i < langkah.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == langkah.length - 1 ? 0 : AppSpacing.itemGap,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.lime,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(
                        color: AppColors.deepForest,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.itemGap),
                  Expanded(
                    child: Text(
                      langkah[i],
                      style: const TextStyle(color: Colors.white, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
