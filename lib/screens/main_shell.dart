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
  });

  final bool isDarkMode;
  final ValueChanged<bool> onDarkModeChanged;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  /// Kategori pembayaran yang diminta dari pintasan (mis. tombol bayar
  /// di halaman Akademik) beserta hitungan permintaannya, agar
  /// PaymentScreen yang sudah hidup di IndexedStack ikut berganti.
  KategoriTagihan? _kategoriBayarAwal;
  int _permintaanKategoriBayar = 0;

  void _bukaBayarKategori(KategoriTagihan kategori) {
    setState(() {
      _kategoriBayarAwal = kategori;
      _permintaanKategoriBayar++;
      _index = 2;
    });
  }

  static const _titles = [
    'Dashboard',
    'Data Akademik',
    'Pembayaran',
    'History',
    'Pengaturan',
  ];

  void _goToTab(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          IconButton(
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
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: IndexedStack(
            index: _index,
            children: [
              DashboardScreen(onGoToTab: _goToTab),
              AkademikScreen(
                onBayarAkademik: () =>
                    _bukaBayarKategori(KategoriTagihan.akademik),
              ),
              PaymentScreen(
                onGoToHistory: () => _goToTab(3),
                kategoriAwal: _kategoriBayarAwal,
                permintaanKategori: _permintaanKategoriBayar,
              ),
              const HistoryScreen(),
              SettingsScreen(
                isDarkMode: widget.isDarkMode,
                onDarkModeChanged: widget.onDarkModeChanged,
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
