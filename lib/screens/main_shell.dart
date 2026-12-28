import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/app_theme.dart';
import '../data/dummy_data.dart';
import 'akademik_screen.dart';
import 'dashboard_screen.dart';
import 'history_screen.dart';
import 'payment_screen.dart';
import '../widgets/logout_confirmation.dart';
import '../widgets/modern_bottom_bar.dart';
import '../widgets/notification_dropdown.dart';
import '../widgets/profile_avatar.dart';
import 'settings_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.isDarkMode,
    required this.onDarkModeChanged,
    required this.onLogout,
  });

  final bool isDarkMode;
  final ValueChanged<bool> onDarkModeChanged;

  /// Kembali ke halaman login (dari tombol power di navbar /
  /// menu Keluar di Pengaturan).
  final VoidCallback onLogout;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  /// Kategori yang diminta pintasan dari halaman lain (mis. tombol
  /// "Bayar Tagihan Akademik" di halaman Akademik) + penandanya, agar
  /// PaymentScreen yang sudah hidup di IndexedStack ikut berganti.
  KategoriTagihan? _kategoriPembayaran;
  int _permintaanKategori = 0;

  static const _titles = [
    'Dashboard',
    'Data Akademik',
    'Pembayaran',
    'History',
    'Pengaturan',
  ];

  /// Notifikasi wali santri (data contoh); status dibacanya disimpan
  /// di sini agar badge lonceng dan isi panel dropdown selalu selaras.
  final List<Notifikasi> _notifikasi = List.of(notifikasiContoh);

  int get _notifBelumDibaca => _notifikasi.where((n) => !n.sudahDibaca).length;

  /// Kunci ikon lonceng untuk menempatkan panel dropdown tepat di
  /// bawahnya.
  final GlobalKey _bellKey = GlobalKey();

  void _goToTab(int index) => setState(() => _index = index);

  /// Tombol power di navbar: dialog konfirmasi yang sama dengan
  /// menu Keluar di Pengaturan, lalu kembali ke login bila setuju.
  Future<void> _konfirmasiKeluar() async {
    if (!await showLogoutConfirmation(context)) return;
    if (!mounted) return;
    widget.onLogout();
  }

  void _bukaNotifikasi() {
    final bellBox = _bellKey.currentContext?.findRenderObject() as RenderBox?;
    if (bellBox == null || !bellBox.attached) return;
    final bellRect = bellBox.localToGlobal(Offset.zero) & bellBox.size;
    showNotifikasiDropdown(
      context,
      initialItems: _notifikasi,
      bellRect: bellRect,
      onItemRead: (id) => setState(() {
        final index = _notifikasi.indexWhere((n) => n.id == id);
        if (index >= 0) {
          _notifikasi[index] = _notifikasi[index].copyWith(sudahDibaca: true);
        }
      }),
      onAllRead: () => setState(() {
        for (var i = 0; i < _notifikasi.length; i++) {
          if (!_notifikasi[i].sudahDibaca) {
            _notifikasi[i] = _notifikasi[i].copyWith(sudahDibaca: true);
          }
        }
      }),
    );
  }

  /// Dari halaman Akademik: buka tab Bayar dengan kategori Akademik
  /// langsung terpilih.
  void _bukaBayarAkademik() {
    setState(() {
      _kategoriPembayaran = KategoriTagihan.akademik;
      _permintaanKategori++;
      _index = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Subjudul santri disembunyikan di layar sangat sempit agar
    // foto profil + judul halaman + aksi di kanan tidak berdesakan.
    final tampilkanSubjudul =
        MediaQuery.sizeOf(context).width >= 360;
    return Scaffold(
      appBar: AppBar(
        // Warna latar halaman sendiri (ivory di tema terang, gelap
        // di mode gelap) mengisi navbar penuh sampai tepi atas
        // layar termasuk area status bar — selaras dengan halaman
        // lain, tidak mendominasi seperti blok hijau sebelumnya.
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        // Lebih tinggi dari bawaan (56) agar judul dua baris punya
        // ruang napas yang nyaman di atas dan bawahnya, terutama
        // di sekitar teks judul halamannya.
        toolbarHeight: 68,
        // Foto profil di kiri sebagai identitas, berdampingan dengan
        // judul — bukan lagi berdempetan dengan tombol power di
        // kanan. Ketuk foto untuk buka tab Pengaturan.
        leadingWidth: 60,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Tooltip(
            message: 'Profil',
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                HapticFeedback.selectionClick();
                _goToTab(4);
              },
              child: const ProfileAvatar(size: 44),
            ),
          ),
        ),
        titleSpacing: 4,
        // Garis bawah tipis agar navbar tetap terdefinisi jelas
        // di atas latar halaman yang transparan.
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 1,
            color: scheme.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _titles[_index],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (tampilkanSubjudul) const SizedBox(height: 3),
            if (tampilkanSubjudul)
              Text(
                '${santriContoh.nama} • Kelas ${santriContoh.kelas}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: appFontFamily,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        actions: [
          _NavbarIconButton(
            tooltip: 'Notifikasi',
            iconKey: _bellKey,
            onPressed: _bukaNotifikasi,
            child: Badge(
              label: Text('$_notifBelumDibaca'),
              isLabelVisible: _notifBelumDibaca > 0,
              // Warna eksplisit: induk AppBar kini putih, ikon di
              // atas kartu permukaan harus tetap terbaca.
              child: Icon(
                Icons.notifications_outlined,
                size: 22,
                color: scheme.onSurface,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Tombol power jadi aksi paling kanan, berjarak 16 dari
          // tepi layar seperti margin foto profil di kiri.
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: _NavbarIconButton(
              tooltip: 'Keluar',
              onPressed: _konfirmasiKeluar,
              child: const Icon(
                Icons.power_settings_new,
                size: 22,
                color: AppColors.errorToken,
              ),
            ),
          ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: IndexedStack(
            index: _index,
            children: [
              DashboardScreen(onGoToTab: _goToTab, isVisible: _index == 0),
              AkademikScreen(
                isVisible: _index == 1,
                onBayarAkademik: _bukaBayarAkademik,
              ),
              PaymentScreen(
                onGoToHistory: () => _goToTab(3),
                kategoriAwal: _kategoriPembayaran,
                permintaanKategori: _permintaanKategori,
              ),
              const HistoryScreen(),
              SettingsScreen(
                isDarkMode: widget.isDarkMode,
                onDarkModeChanged: widget.onDarkModeChanged,
                onLogout: widget.onLogout,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: ModernBottomBar(
        selectedIndex: _index,
        onTap: _goToTab,
      ),
    );
  }
}

/// Tombol kotak membulat seragam untuk aksi navbar (notifikasi &
/// power): latar permukaan + border tipis, ukuran tetap 44px.
class _NavbarIconButton extends StatelessWidget {
  const _NavbarIconButton({
    required this.tooltip,
    required this.onPressed,
    required this.child,
    this.iconKey,
  });

  final String tooltip;
  final VoidCallback onPressed;
  final Widget child;

  /// Kunci khusus lonceng, untuk posisi panel notifikasi.
  final Key? iconKey;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: IconButton(
          key: iconKey,
          tooltip: tooltip,
          padding: EdgeInsets.zero,
          iconSize: 22,
          onPressed: () {
            HapticFeedback.selectionClick();
            onPressed();
          },
          icon: child,
        ),
      ),
    );
  }
}
