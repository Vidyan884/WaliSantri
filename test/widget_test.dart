import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wali_santri/main.dart';
import 'package:wali_santri/screens/akademik_screen.dart';

/// Masuk lewat halaman login yang tampil setelah splash screen:
/// isi nama wali & NIS santri contoh (belum verifikasi ke backend),
/// lalu ketuk Masuk sampai Dashboard tampil.
Future<void> _login(WidgetTester tester) async {
  expect(find.text('Masuk'), findsOneWidget);
  await tester.enterText(find.byType(TextField).first, 'H. Abdul Rahman');
  await tester.enterText(find.byType(TextField).last, '2024-001');
  await tester.ensureVisible(find.text('Masuk'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Masuk'));
  await tester.pumpAndSettle();
  // Stepper onboarding tampil setelah login pertama — lewati agar
  // masuk ke Dashboard (seperti pengguna yang memilih Lewati).
  await tester.tap(find.text('Lewati'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('bottom navigation menampilkan 5 tab utama', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const WaliSantriApp());
    await tester.pumpAndSettle();
    await _login(tester);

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

    // Kehadiran per mata pelajaran mengikuti jadwal pelajaran:
    // satu baris per mapel di jadwal, dengan hitungan & persentase akhir.
    await tester.ensureVisible(find.text('Kehadiran per mata pelajaran'));
    await tester.pumpAndSettle();
    expect(find.text('Kehadiran per mata pelajaran'), findsOneWidget);
    expect(find.textContaining('pertemuan'), findsNWidgets(4));
    expect(find.text('17/18 pertemuan • 94% • Izin 1'), findsOneWidget);
    expect(find.text('19/20 pertemuan • 95% • Sakit 1'), findsOneWidget);

    // Ketuk Matematika membuka detail absensi per tanggal.
    await tester.ensureVisible(find.text('17/18 pertemuan • 94% • Izin 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('17/18 pertemuan • 94% • Izin 1'));
    await tester.pumpAndSettle();
    expect(find.text('Absensi Matematika'), findsOneWidget);
    expect(find.text('Semua (18)'), findsOneWidget);
    expect(find.text('Hadir (17)'), findsOneWidget);
    expect(find.text('Izin (1)'), findsOneWidget);
    expect(find.text('Sakit (0)'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Selasa, 1 Desember 2026'),
      250,
      // Halaman detail di atas Akademik: Scrollable terakhir miliknya.
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    expect(find.text('Selasa, 1 Desember 2026'), findsOneWidget);

    // Filter Izin hanya menampilkan tanggal izinnya (Jumat, 11 Des 2026).
    await tester.ensureVisible(find.text('Izin (1)'));
    await tester.tap(find.text('Izin (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Jumat, 11 Desember 2026'), findsOneWidget);
    expect(find.text('Selasa, 1 Desember 2026'), findsNothing);

    // Filter Sakit kosong -> pesan kosong, lalu kembali ke Akademik.
    await tester.tap(find.text('Sakit (0)'));
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada absensi sakit bulan ini'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Kehadiran per mata pelajaran'), findsOneWidget);

    // Pembayaran Akademik di halaman ini BUKAN Coming Soon: tagihan
    // akademik + totalnya tampil, dan tombol bayarnya membuka tab
    // Bayar dengan kategori Akademik terpilih.
    // (Geser daftar ke atas dulu agar kartu di bagian atas ter-build.)
    await tester.drag(
      find.text('Kehadiran per mata pelajaran'),
      const Offset(0, 1200),
    );
    await tester.pumpAndSettle();
    expect(find.text('Total tagihan Akademik'), findsOneWidget);
    expect(find.text('Bayar Tagihan Akademik'), findsOneWidget);
    await tester.ensureVisible(find.text('Bayar Tagihan Akademik'));
    await tester.tap(find.text('Bayar Tagihan Akademik'));
    await tester.pumpAndSettle();
    expect(find.text('Tagihan Akademik belum dibayar'), findsOneWidget);

    // Alur pembayaran tetap teruji lewat tab Bayar: pilih kategori
    // Akademik di sana, tagihan akademiknya tampil beserta cara bayarnya.
    await tester.tap(find.text('Bayar').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Akademik').first);
    await tester.pumpAndSettle();
    expect(find.text('Tagihan Akademik belum dibayar'), findsOneWidget);
    expect(find.text('SPP Desember 2026'), findsOneWidget);
    expect(find.text('Total pembayaran'), findsOneWidget);
    expect(find.text('Bank Al-Amien'), findsWidgets);
    expect(find.text('Cash (Tunai)'), findsWidgets);

    // Bayar Sekarang untuk SPP saja (tagihan pertama tercentang)
    // menampilkan kode VA yang berbeda dari tagihan dapur.
    await tester.ensureVisible(find.text('Bayar Sekarang'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bayar Sekarang'));
    await tester.pumpAndSettle();
    expect(find.text('8801 2024 0010 3953'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Batal'),
      ),
    );
    await tester.pumpAndSettle();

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

  testWidgets('logo jadwal hari ini sama dengan kehadiran per mapel', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const WaliSantriApp());
    await tester.pumpAndSettle();
    await _login(tester);

    await tester.tap(find.text('Akademik').last);
    await tester.pumpAndSettle();

    // Aset logo mapel 36x36 yang sedang tampil di halaman Akademik,
    // urut sesuai jadwal (Matematika, Bahasa Arab, Fiqih, IPA).
    List<String> ikonMapel36() => tester
        .widgetList<SvgPicture>(
          find.descendant(
            of: find.byType(AkademikScreen),
            matching: find.byType(SvgPicture),
          ),
        )
        .where((w) => w.width == 36 && w.height == 36)
        .map((w) => (w.bytesLoader as SvgAssetLoader).assetName)
        .toList();

    await tester.ensureVisible(find.text('Jadwal hari ini'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Kehadiran per mata pelajaran'));
    await tester.pumpAndSettle();

    // Di ukuran layar uji ini kedua section ikut ter-build: 4 logo
    // Jadwal hari ini diikuti 4 logo Kehadiran per mapel, dengan
    // urutan mapel yang sama — jadi daftarnya logoExpected dua kali.
    const logoExpected = [
      'assets/images/icons/icon_mathematics.svg',
      'assets/images/icons/icon_arabic.svg',
      'assets/images/icons/icon_fiqih.svg',
      'assets/images/icons/icon_science.svg',
    ];
    expect(ikonMapel36(), [...logoExpected, ...logoExpected]);
  });

  testWidgets(
    'bayar diawali pilih kategori, dapur hanya tampilkan tagihan dapur',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const WaliSantriApp());
      await tester.pumpAndSettle();
      await _login(tester);

      // Masuk tab Bayar: yang tampil hanya pilihan kategori, belum ada tagihan.
      await tester.tap(find.text('Bayar').last);
      await tester.pumpAndSettle();
      expect(
        find.text('Kelola pembayaran santri dengan mudah.'),
        findsOneWidget,
      );
      expect(
        find.text('Pilih folder untuk melihat rincian tagihan.'),
        findsOneWidget,
      );
      expect(find.text('Akademik'), findsWidgets);
      expect(find.text('Dapur'), findsWidgets);
      expect(find.text('Tagihan Dapur belum dibayar'), findsNothing);
      expect(find.text('Total pembayaran'), findsNothing);
      expect(find.text('Bayar Sekarang'), findsNothing);

      // Klik Dapur: hanya tagihan dapur yang muncul, tagihan akademik
      // tidak, dan folder Akademik disingkirkan dari layout (teks
      // 'Akademik' yang tersisa hanya label bottom navigation).
      await tester.tap(find.text('Dapur').first);
      await tester.pumpAndSettle();
      expect(find.text('Tagihan Dapur belum dibayar'), findsOneWidget);
      expect(find.text('Biaya Makan Santri Desember 2026'), findsOneWidget);
      expect(find.text('SPP Desember 2026'), findsNothing);
      expect(find.text('Dapur'), findsOneWidget);
      expect(find.text('Akademik'), findsOneWidget);
      // Muncul sebagai nominal di daftar dan sebagai total pembayaran.
      expect(find.text('Rp300.000'), findsWidgets);
      expect(find.text('Bank Al-Amien'), findsWidgets);
      expect(find.text('Cash (Tunai)'), findsWidgets);

      // Kembali: keluar dari Dapur, kedua folder pilihan tampil lagi
      // dan rincian tagihan dapur hilang.
      await tester.tap(find.text('Kembali'));
      await tester.pumpAndSettle();
      expect(
        find.text('Pilih folder untuk melihat rincian tagihan.'),
        findsOneWidget,
      );
      expect(find.text('Tagihan Dapur belum dibayar'), findsNothing);
      expect(find.text('Dapur'), findsOneWidget);
      expect(find.text('Akademik'), findsNWidgets(2));

      // Klik Akademik: sebaliknya, folder Dapur yang disingkirkan dan
      // hanya tagihan akademik yang muncul.
      await tester.tap(find.text('Akademik').first);
      await tester.pumpAndSettle();
      expect(find.text('Tagihan Akademik belum dibayar'), findsOneWidget);
      expect(find.text('SPP Desember 2026'), findsOneWidget);
      expect(find.text('Biaya Makan Santri Desember 2026'), findsNothing);
      expect(find.text('Dapur'), findsNothing);
      expect(find.text('Akademik'), findsNWidgets(2));

      // Keluar dari Akademik juga mengembalikan kedua pilihan folder.
      await tester.tap(find.text('Kembali'));
      await tester.pumpAndSettle();
      expect(find.text('Tagihan Akademik belum dibayar'), findsNothing);
      expect(find.text('Dapur'), findsOneWidget);
      expect(find.text('Akademik'), findsNWidgets(2));

      // Tombol Bayar Sekarang ada di kartu total. Masuk Dapur lagi
      // untuk mengujinya (metode default: Bank Al-Amien).
      await tester.tap(find.text('Dapur').first);
      await tester.pumpAndSettle();

      // FilledButton.icon adalah subclass privat FilledButton, jadi
      // dicari lewat teksnya + ancestor bySubtype (bukan byType).
      final tombolBayar = find.text('Bayar Sekarang');
      await tester.ensureVisible(tombolBayar);
      await tester.pumpAndSettle();
      expect(tombolBayar, findsOneWidget);
      FilledButton tombol() => tester.widget<FilledButton>(
        find.ancestor(
          of: tombolBayar,
          matching: find.bySubtype<FilledButton>(),
        ),
      );
      expect(tombol().onPressed, isNotNull);

      // Tanpa tagihan tercentang (total Rp0) tombol Bayar nonaktif.
      await tester.ensureVisible(find.byType(CheckboxListTile).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(CheckboxListTile).first);
      await tester.pumpAndSettle();
      expect(find.text('Rp0'), findsOneWidget);
      expect(tombol().onPressed, isNull);

      // Centang lagi: tombol Bayar aktif kembali.
      await tester.tap(find.byType(CheckboxListTile).first);
      await tester.pumpAndSettle();
      expect(tombol().onPressed, isNotNull);

      // Klik Bayar Sekarang membuka dialog konfirmasi berisi rincian
      // tagihan, total, dan metode pembayaran.
      await tester.ensureVisible(tombolBayar);
      await tester.tap(tombolBayar);
      await tester.pumpAndSettle();
      expect(find.text('Konfirmasi pembayaran'), findsOneWidget);
      // Baris rincian di dalam dialog (judul tagihan yang sama juga
      // ada di daftar di belakang dialog).
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.textContaining('Biaya Makan Santri Desember 2026'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.textContaining('Total Rp300.000 via Bank Al-Amien'),
        ),
        findsOneWidget,
      );
      // Kode VA langsung muncul di dialog untuk Bank Al-Amien:
      // 8801 (bank contoh) + NIS 2024001 + hash tagihan/total + checksum.
      expect(find.text('Kode Virtual Account (VA)'), findsOneWidget);
      expect(find.text('8801 2024 0010 9061'), findsOneWidget);
      expect(find.byTooltip('Salin kode VA'), findsOneWidget);

      // Batal menutup dialog tanpa memicu toast pembayaran.
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Batal'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Konfirmasi pembayaran'), findsNothing);
      expect(find.text('Siap bayar via Bank Al-Amien'), findsNothing);

      // Pilihan tagihan yang sama menghasilkan kode VA yang sama.
      await tester.ensureVisible(tombolBayar);
      await tester.tap(tombolBayar);
      await tester.pumpAndSettle();
      expect(find.text('8801 2024 0010 9061'), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Batal'),
        ),
      );
      await tester.pumpAndSettle();

      // Metode Cash tidak memakai kode VA.
      await tester.ensureVisible(find.text('Cash (Tunai)').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cash (Tunai)').first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(tombolBayar);
      await tester.tap(tombolBayar);
      await tester.pumpAndSettle();
      expect(find.text('Konfirmasi pembayaran'), findsOneWidget);
      expect(find.text('Kode Virtual Account (VA)'), findsNothing);
      expect(find.text('8801 2024 0010 9061'), findsNothing);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.textContaining('tidak memakai kode VA'),
        ),
        findsOneWidget,
      );
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Batal'),
        ),
      );
      await tester.pumpAndSettle();

      // Kembali ke Bank Al-Amien untuk konfirmasi pembayaran di bawah.
      await tester.ensureVisible(find.text('Bank Al-Amien').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bank Al-Amien').first);
      await tester.pumpAndSettle();

      // Konfirmasi Bayar menutup dialog dan menampilkan toast sukses
      // berisi langkah penyelesaian sesuai metode terpilih.
      await tester.ensureVisible(tombolBayar);
      await tester.tap(tombolBayar);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Bayar'),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Siap bayar via Bank Al-Amien'), findsOneWidget);
      // Potongan khas pesan toast (langkah instruksi di belakangnya
      // juga diawali "Transfer Rp300.000...").
      expect(
        find.textContaining('lalu simpan bukti transfernya'),
        findsOneWidget,
      );
    },
  );

  testWidgets('bottom bar responsif di layar kecil dan tablet', (tester) async {
    addTearDown(tester.view.reset);

    // Layar HP kecil
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(const WaliSantriApp());
    await tester.pumpAndSettle();
    await _login(tester);
    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Bayar'), findsWidgets);

    await tester.tap(find.text('Bayar').last);
    await tester.pumpAndSettle();
    expect(
      find.text('Pilih folder untuk melihat rincian tagihan.'),
      findsOneWidget,
    );

    // Tablet/desktop: bar tetap muat dan semua menu bisa ditekan
    tester.view.physicalSize = const Size(1280, 800);
    await tester.pumpAndSettle();
    expect(find.text('Pengaturan'), findsWidgets);
    await tester.tap(find.text('Dashboard').last);
    await tester.pumpAndSettle();
    // Hero kini mengikuti tinggi kartu sebenarnya; di metrik font uji
    // kartu santri berada tepat di bawah jangkauan build awal ListView.
    await tester.scrollUntilVisible(find.text('KARTU SANTRI DIGITAL'), 120);
    expect(find.text('KARTU SANTRI DIGITAL'), findsOneWidget);

    // Layout lebar Akademik: kehadiran per mapel tampil dua kolom.
    // Di viewport 800px kartu Kehadiran belum ter-build sampai di-scroll.
    await tester.tap(find.text('Akademik').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Kehadiran per mata pelajaran'),
      250,
    );
    await tester.pumpAndSettle();
    expect(find.text('Kehadiran per mata pelajaran'), findsOneWidget);
    expect(find.text('12/12 pertemuan • 100%'), findsOneWidget);
  });

  testWidgets('mode gelap aktif dari Pengaturan', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const WaliSantriApp());
    await tester.pumpAndSettle();
    await _login(tester);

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

  testWidgets('bagian nilai terakhir coming soon bisa diingatkan', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const WaliSantriApp());
    await tester.pumpAndSettle();

    await _login(tester);
    await tester.tap(find.text('Akademik').last);
    await tester.pumpAndSettle();
    expect(find.text('Nilai terakhir'), findsOneWidget);

    // Bagian Nilai terakhir sendiri yang Coming Soon (bukan daftar
    // nilai): geser sampai kartu Coming Soon-nya tampil.
    await tester.ensureVisible(find.text('Nilai terakhir'));
    await tester.pumpAndSettle();

    // Coming Soon hanya untuk Nilai/Rapor — jadwal & info akademik
    // sudah ada isinya dan tidak lagi disebut Coming Soon.
    expect(find.text('Segera hadir'), findsOneWidget);
    expect(find.text('COMING SOON'), findsOneWidget);
    expect(find.text('Nilai & Rapor Segera Hadir'), findsOneWidget);
    expect(find.text('Rapor & hasil ujian'), findsOneWidget);
    expect(find.text('Jadwal sebulan penuh'), findsNothing);
    expect(find.text('Info akademik terbaru'), findsNothing);

    await tester.ensureVisible(find.text('Ingatkan Saya'));
    await tester.tap(find.text('Ingatkan Saya'));
    await tester.pump(const Duration(milliseconds: 600));
    // Toast AppToast: judul + pesan sebagai dua Text terpisah.
    expect(find.text('Siap, tercatat!'), findsOneWidget);
    expect(
      find.text('Kami akan kabari saat fitur nilai tersedia.'),
      findsOneWidget,
    );
  });

  testWidgets('setelah splash tampil login, lalu masuk & kembali saat keluar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const WaliSantriApp());
    await tester.pumpAndSettle();

    // Splash selesai -> halaman login (logo Al-Amien + nama WaliSantri),
    // tanpa pendaftaran: tidak ada tab/pilihan Signup.
    // Wordmark dirender sebagai RichText (titik lime) — cari teks gabungannya.
    expect(find.textContaining('WaliSantri'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Signup'), findsNothing);

    // Isian kosong -> pesan validasi, tetap di halaman login.
    await tester.tap(find.text('Masuk'));
    await tester.pump();
    expect(find.text('Masukkan nama wali Anda.'), findsOneWidget);
    expect(find.text('Masukkan NIS santri Anda.'), findsOneWidget);

    // Nama wali saja belum cukup: NIS (kata sandi) masih diminta.
    await tester.enterText(find.byType(TextField).first, 'H. Abdul Rahman');
    await tester.tap(find.text('Masuk'));
    await tester.pump();
    expect(find.text('Masukkan nama wali Anda.'), findsNothing);
    expect(find.text('Masukkan NIS santri Anda.'), findsOneWidget);

    // Nama wali + NIS santri terisi -> stepper onboarding -> Dashboard.
    await tester.enterText(find.byType(TextField).last, '2024-001');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('SELAMAT DATANG'), findsOneWidget);
    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();
    expect(find.text('KARTU SANTRI DIGITAL'), findsOneWidget);

    // Keluar dari Pengaturan -> kembali ke halaman login.
    await tester.tap(find.text('Pengaturan').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Keluar'));
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    expect(find.text('Keluar dari WaliSantri?'), findsOneWidget);
    await tester.tap(find.text('Keluar').last);
    await tester.pumpAndSettle();
    expect(find.text('Masuk'), findsOneWidget);
  });
}
