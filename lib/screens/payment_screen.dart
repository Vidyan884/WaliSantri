import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../data/dummy_data.dart';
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

/// Alur pembayaran dua tahap:
/// 1. Pilih kategori — hanya **Akademik** atau **Dapur** yang ditawarkan.
/// 2. Muncul tagihan yang belum dibayar dari kategori terpilih, lalu
///    cara bayar (Bank Al-Amien / Cash) dan instruksinya.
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

  int get _totalTerpilih => tagihanContoh
      .where((t) => _terpilih.contains(t.id))
      .fold(0, (sum, t) => sum + t.nominal);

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

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text(
          'Pilih kategori pembayaran terlebih dahulu, lalu tentukan '
          'tagihan dan cara bayarnya: Bank Al-Amien atau Cash.',
          style: TextStyle(color: mutedTextColor(context)),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        const SectionTitle(
          icon: Icons.category_outlined,
          title: 'Pilih kategori pembayaran',
        ),
        // Dua kartu kategori bersampingan (grid 2 kolom), tinggi sama.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _KartuKategori(
                  icon: Icons.school_outlined,
                  judul: 'Akademik',
                  subjudul: _ringkasanKategori(KategoriTagihan.akademik),
                  terpilih: kategori == KategoriTagihan.akademik,
                  onTap: () => _pilihKategori(KategoriTagihan.akademik),
                ),
              ),
              const SizedBox(width: AppSpacing.itemGap),
              Expanded(
                child: _KartuKategori(
                  icon: Icons.restaurant_outlined,
                  judul: 'Dapur',
                  subjudul: _ringkasanKategori(KategoriTagihan.dapur),
                  terpilih: kategori == KategoriTagihan.dapur,
                  onTap: () => _pilihKategori(KategoriTagihan.dapur),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        if (kategori == null)
          Container(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: isDark ? 0.14 : 0.08),
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.18),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.touch_app_outlined,
                  color: isDark ? AppColors.primary : AppColors.primaryDark,
                ),
                const SizedBox(width: AppSpacing.itemGap),
                Expanded(
                  child: Text(
                    'Pilih kategori Akademik atau Dapur untuk melihat '
                    'tagihan yang belum dibayar.',
                    style: TextStyle(color: mutedTextColor(context)),
                  ),
                ),
              ],
            ),
          )
        else ...[
          Row(
            children: [
              Expanded(
                child: SectionTitle(
                  icon: Icons.receipt_long_outlined,
                  title: 'Tagihan ${kategori.label} belum dibayar',
                ),
              ),
              TextButton(
                onPressed: () => setState(() {
                  _kategori = null;
                  _terpilih.clear();
                }),
                child: const Text('Ganti'),
              ),
            ],
          ),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < tagihanKategori.length; i++) ...[
                  CheckboxListTile(
                    value: _terpilih.contains(tagihanKategori[i].id),
                    onChanged: (v) => _toggle(tagihanKategori[i], v),
                    activeColor: AppColors.primary,
                    checkColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    title: Text(
                      tagihanKategori[i].label,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      'Jatuh tempo ${tagihanKategori[i].jatuhTempo}',
                      style: TextStyle(color: mutedTextColor(context)),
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
                  if (i != tagihanKategori.length - 1) const Divider(height: 1),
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
            onTap: () => setState(() => _metode = MetodePembayaran.bankAlAmien),
          ),
          const SizedBox(height: AppSpacing.itemGap),
          _KartuPilihan(
            icon: Icons.money_outlined,
            judul: 'Cash (Tunai)',
            subjudul: 'Bayar tunai langsung di kantor bendahara pondok',
            terpilih: _metode == MetodePembayaran.cash,
            onTap: () => setState(() => _metode = MetodePembayaran.cash),
          ),
          const SizedBox(height: AppSpacing.cardPadding),
          _TotalDanInstruksi(
            total: _totalTerpilih,
            metode: _metode,
            onLihatHistory: widget.onGoToHistory,
          ),
        ],
      ],
    );
  }

  /// Ringkasan satu kartu kategori, mis. "2 tagihan • Rp525.000".
  String _ringkasanKategori(KategoriTagihan kategori) {
    final daftar = _tagihanUntuk(kategori);
    final total = daftar.fold<int>(0, (sum, t) => sum + t.nominal);
    return '${daftar.length} tagihan belum dibayar • ${formatRupiah(total)}';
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

/// Kartu kategori untuk grid dua kolom (Akademik | Dapur): ikon dan
/// indikator radio di baris atas, judul dan ringkasan di bawahnya,
/// agar tetap lega di lebar setengah layar.
class _KartuKategori extends StatelessWidget {
  const _KartuKategori({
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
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
                  const Spacer(),
                  _CheckBadge(terpilih: terpilih),
                ],
              ),
              const SizedBox(height: AppSpacing.itemGap),
              Text(
                judul,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 2),
              Text(subjudul, style: TextStyle(color: mutedTextColor(context))),
            ],
          ),
        ),
      ),
    );
  }
}

class _TotalDanInstruksi extends StatelessWidget {
  const _TotalDanInstruksi({
    required this.total,
    required this.metode,
    required this.onLihatHistory,
  });

  final int total;
  final MetodePembayaran metode;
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
        'Transfer ${formatRupiah(total)} ke rekening Bank Al-Amien '
            'atas nama pondok (nomor rekening resmi menyusul dari pondok).',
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
