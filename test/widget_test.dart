import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wali_santri/main.dart';

void main() {
  testWidgets('bottom navigation menampilkan 5 tab utama', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const WaliSantriApp());
    await tester.pumpAndSettle();

    // Dashboard aktif saat pertama dibuka.
    expect(find.text('KARTU SANTRI DIGITAL'), findsOneWidget);
    expect(find.text('Pilih Cara Bayar'), findsOneWidget);

    // Tab Data Akademik (.last = label di bottom navigation, bukan menu cepat)
    await tester.tap(find.text('Akademik').last);
    await tester.pumpAndSettle();
    expect(find.text('Jadwal hari ini'), findsOneWidget);
    expect(find.text('Kehadiran bulan ini'), findsOneWidget);
    expect(find.text('Nilai terakhir'), findsOneWidget);
    expect(find.text('92%'), findsOneWidget);

    // Menu bayar di halaman Akademik membuka tab Bayar dengan kategori
    // Akademik langsung terpilih beserta tagihan belum dibayarnya.
    await tester.ensureVisible(find.text('Bayar Tagihan Akademik'));
    await tester.tap(find.text('Bayar Tagihan Akademik'));
    await tester.pumpAndSettle();
    expect(find.text('Tagihan Akademik belum dibayar'), findsOneWidget);
    expect(find.text('SPP Desember 2026'), findsOneWidget);
    expect(find.text('Total pembayaran'), findsOneWidget);
    expect(find.text('Bank Al-Amien'), findsWidgets);
    expect(find.text('Cash (Tunai)'), findsWidgets);

    // Pilih Cash -> instruksi cara bayar Cash tampil
    await tester.ensureVisible(find.text('Cash (Tunai)').first);
    await tester.tap(find.text('Cash (Tunai)').first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Cara bayar Cash (Tunai)'));
    expect(find.text('Cara bayar Cash (Tunai)'), findsOneWidget);
    expect(find.textContaining('Bayar tunai sebesar'), findsOneWidget);

    // Tab History
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('Total sudah dibayar'), findsOneWidget);

    // Tab Pengaturan
    await tester.tap(find.text('Pengaturan').last);
    await tester.pumpAndSettle();
    expect(find.text('Mode gelap'), findsOneWidget);
    expect(find.text('Notifikasi pembayaran'), findsOneWidget);
  });

  testWidgets(
    'bayar diawali pilih kategori, dapur hanya tampilkan tagihan dapur',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const WaliSantriApp());
      await tester.pumpAndSettle();

      // Masuk tab Bayar: yang tampil hanya pilihan kategori, belum ada tagihan.
      await tester.tap(find.text('Bayar').last);
      await tester.pumpAndSettle();
      expect(find.text('Pilih kategori pembayaran'), findsOneWidget);
      expect(find.text('Akademik'), findsWidgets);
      expect(find.text('Dapur'), findsWidgets);
      expect(find.text('Tagihan Dapur belum dibayar'), findsNothing);
      expect(find.text('Total pembayaran'), findsNothing);

      // Klik Dapur: hanya tagihan dapur yang muncul, tagihan akademik tidak.
      await tester.tap(find.text('Dapur').first);
      await tester.pumpAndSettle();
      expect(find.text('Tagihan Dapur belum dibayar'), findsOneWidget);
      expect(find.text('Biaya Makan Santri Desember 2026'), findsOneWidget);
      expect(find.text('SPP Desember 2026'), findsNothing);
      // Muncul sebagai nominal di daftar dan sebagai total pembayaran.
      expect(find.text('Rp300.000'), findsWidgets);
      expect(find.text('Bank Al-Amien'), findsWidgets);
      expect(find.text('Cash (Tunai)'), findsWidgets);
    },
  );

  testWidgets('bottom bar responsif di layar kecil dan tablet', (tester) async {
    addTearDown(tester.view.reset);

    // Layar HP kecil
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(const WaliSantriApp());
    await tester.pumpAndSettle();
    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Bayar'), findsWidgets);

    await tester.tap(find.text('Bayar').last);
    await tester.pumpAndSettle();
    expect(find.text('Pilih kategori pembayaran'), findsOneWidget);

    // Tablet/desktop: bar tetap muat dan semua menu bisa ditekan
    tester.view.physicalSize = const Size(1280, 800);
    await tester.pumpAndSettle();
    expect(find.text('Pengaturan'), findsWidgets);
    await tester.tap(find.text('Dashboard').last);
    await tester.pumpAndSettle();
    expect(find.text('KARTU SANTRI DIGITAL'), findsOneWidget);
  });

  testWidgets('mode gelap aktif dari Pengaturan', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const WaliSantriApp());
    await tester.pumpAndSettle();

    MaterialApp app() => tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app().themeMode, ThemeMode.light);

    await tester.tap(find.text('Pengaturan').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch).last);
    await tester.pumpAndSettle();
    expect(app().themeMode, ThemeMode.dark);

    // Halaman lain tetap terbaca di mode gelap.
    await tester.tap(find.text('Dashboard').last);
    await tester.pumpAndSettle();
    expect(find.text('KARTU SANTRI DIGITAL'), findsOneWidget);
  });
}
