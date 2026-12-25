import 'package:flutter/material.dart';

import '../data/dummy_data.dart';
import 'akademik_screen.dart';
import 'dashboard_screen.dart';
import 'history_screen.dart';
import 'payment_screen.dart';
import '../widgets/modern_bottom_bar.dart';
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

  /// Kembali ke halaman login (dari menu Keluar di Pengaturan).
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

  void _goToTab(int index) => setState(() => _index = index);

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
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        title: Text(_titles[_index]),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: IconButton(
                tooltip: 'Notifikasi',
                icon: const Badge(
                  label: Text('2'),
                  child: Icon(Icons.notifications_outlined),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Belum ada notifikasi baru (data contoh)'),
                    ),
                  );
                },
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
