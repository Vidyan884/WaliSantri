# WaliSantri

Aplikasi Flutter untuk orang tua/wali santri (Android & iOS). Versi pertama ini
berisi kerangka utama dengan data contoh — belum terhubung ke backend/API SAS.
Alur masuk aplikasi: **splash screen → halaman login → halaman utama**;
keluar dari Pengaturan kembali ke halaman login. Halaman login
(`lib/screens/login_screen.dart`, meniru `assets/images/contohlogin.jpg`
dengan logo Al-Amien, nama WaliSantri, dan warna aplikasi) **tidak punya
pendaftaran** — hanya login. Isiannya **nama wali** dan **NIS santri yang
terdaftar** sebagai kata sandi (tersamarkan), bukan e-mail; untuk sementara
hanya divalidasi tidak kosong (belum verifikasi akun ke backend).
Pembayaran **tanpa QR code sama sekali** (bukan QRIS): wali memilih kategori
**Akademik** atau **Dapur** terlebih dahulu, lalu tagihan yang belum dibayar
pada kategori itu, lalu cara bayar **Bank Al-Amien** (transfer) atau **Cash**
(tunai di kantor bendahara), dan mengikuti instruksi untuk metode yang dipilih.

## Halaman (bottom navigation)

1. **Dashboard** — kartu santri digital, tagihan terdekat, ringkasan kehadiran/nilai, pengumuman.
2. **Data Akademik** (label tab: *Akademik*) — profil santri, pembayaran Akademik (daftar tagihan akademik + total + tombol ke tab Bayar dengan kategori Akademik terpilih), absensi bulan ini beserta kehadiran per mata pelajaran sesuai jadwal (ketuk mapel untuk melihat absensi per tanggal, bisa difilter Hadir/Izin/Sakit), jadwal hari ini, dan bagian **Nilai terakhir yang Coming Soon** (fitur Nilai/Rapor belum tersedia, jadi di situ hanya kartu penanda Coming Soon + tombol Ingatkan Saya). Coming Soon hanya untuk Nilai — Pembayaran, Jadwal, dan Kehadiran bukan Coming Soon.
3. **Bayar** — saat masuk hanya ada pilihan kategori **Akademik** atau **Dapur**; setelah salah satu dipilih, muncul tagihan kategori itu yang belum dibayar, lalu pilih cara bayar **Bank Al-Amien** atau **Cash (tunai)** dan ikuti instruksinya. Tidak ada QR code.
4. **History** — total sudah dibayar + daftar riwayat dengan filter Semua/Lunas/Menunggu.
5. **Pengaturan** — profil wali, notifikasi pembayaran, mode gelap (berfungsi), menu lain (masih contoh).

Bottom navigation berupa bar melayang rounded (`lib/widgets/modern_bottom_bar.dart`)
dengan tombol **Bayar** lingkaran di tengah; lebarnya dibatasi di tablet/desktop.
File komponen bottom bar tidak diubah dalam redesign — warnanya mengikuti token
warna aplikasi (emerald) sesuai permintaan terakhir.

Warna aplikasi mengikuti hijau emerald brand SAS (`alAmien/sas/src/style.css`):
primary `#059669` (emerald-600), gelap `#047857` (700), dalam `#065F46` (800),
terang `#10B981` (500), aksen lembut `#ECFDF5` (50), teks sekunder slate
`#64748B`, latar `#EEF6DF` — definisinya di `lib/app/app_theme.dart`.
Redesign visual terakhir menambahkan aksen lime `#B7E629` (hanya sebagai
aksen), latar gelap `#09150D` dan kartu gelap `#14271A`, serta gradasi kartu
santri deep forest `#102719` → dark green pada Dashboard & Akademik.
Konten halaman dibatasi maks 760px agar tetap proporsional di tablet/desktop.
Audit lengkapnya ada di `DOKUMENTASI_UI_UX_WEBSITE.md` (ditulis sebelum
pergantian warna ini).
Data contoh ada di `lib/data/dummy_data.dart` (tandai `TODO` untuk diganti API nanti).

## Menjalankan

```bash
flutter pub get
flutter run -d chrome    # preview cepat di browser (platform web ditambahkan untuk ini)
flutter run              # ke emulator/device Android yang terhubung (butuh device Android!)
flutter test             # test widget navigasi
flutter analyze
```

Tanpa device Android yang terhubung, `flutter run` akan berhenti di
"No supported devices connected". Pilihan device Android:
hubungkan HP dengan USB debugging, atau jalankan emulator yang sudah ada
(`flutter emulators --launch Medium_Phone_API_36.1`, lalu `flutter run` lagi).
Perhatian: emulator & build Android butuh ruang disk kosong yang cukup —
disk C: sempat nyaris penuh (lihat catatan di bawah).

APK debug (arm64):

```bash
flutter build apk --debug --target-platform android-arm64
# hasil: build/app/outputs/flutter-apk/app-debug.apk
```

Build iOS harus dilakukan di Mac dengan Xcode (`flutter build ios` / jalankan dari Xcode),
karena iOS tidak bisa di-build di Windows. Folder `ios/` sudah dibuat dan nama
tampilannya sudah `WaliSantri` (Android juga: `android:label="WaliSantri"`).

## Catatan lingkungan

- Flutter 3.35.5 / Dart 3.9.2 di `C:\flutter` sudah terpasang dan Android SDK licenses sudah diterima.
- `flutter doctor` masih melaporkan Visual Studio belum lengkap — itu hanya
  berpengaruh untuk build aplikasi Windows desktop, tidak untuk Android/iOS.
- Disk C: sempat penuh (0 GB bebas) saat build APK pertama; build arm64 berhasil
  setelahnya. Kosongkan ruang disk bila build berikutnya gagal soal ruang.

## Status terakhir (disimpan untuk dilanjutkan nanti)

Terakhir diperbarui: 23 Desember 2026. Project **belum** berupa git repository —
semua perubahan tersimpan sebagai file di folder ini.

Selesai & terverifikasi (`flutter analyze` ✅, `flutter test` ✅ 3 test, `flutter build web` ✅):

- Kerangka 5 halaman + bottom navigation melayang modern (tombol Bayar lingkaran di tengah).
  File bottom bar tidak diubah selama redesign (SHA-256 `94B7A704…903`); warnanya kini
  mengikuti token emerald aplikasi.
- Redesign UI/UX kelima halaman selesai (design system di `lib/app/app_theme.dart` +
  `lib/widgets/common_widgets.dart`): palet **hijau emerald SAS** (`alAmien/sas`:
  primary `#059669`, gelap `#047857`, dalam `#065F46`, terang `#10B981`, lembut `#ECFDF5`).
- Bayar: pilih kategori Akademik/Dapur → tagihan kategori itu yang belum dibayar → Bank Al-Amien / Cash (tunai), tanpa QR code/QRIS. Pembayaran Akademik di halaman Akademik sudah aktif (tagihan + total + tombol pintas ke tab Bayar kategori Akademik); yang masih Coming Soon hanya fitur Nilai/Rapor — bagian Nilai terakhir di halaman Akademik sendiri berupa kartu Coming Soon.
- Redesign visual (dari prompt desain ChatGPT): token lime `#B7E629`, gradasi kartu santri, radius kartu 20, tombol pill, mode gelap deep forest — visual saja, struktur/logika/data tetap. File `lib/widgets/modern_bottom_bar.dart` **tidak diubah sama sekali** (SHA-256 `94B7A704…903` tetap sama sebelum–sesudah) dan nilai token yang dibacanya (`primary`/`primaryDark`/`textMuted`) dipertahankan persis.
- Audit lengkap sebelum redesign ada di `DOKUMENTASI_UI_UX_WEBSITE.md`.

Belum dikerjakan / menunggu tahap lanjut:

- Integrasi backend SAS & login wali santri sungguhan (halaman login sudah ada sebagai contoh — nama wali + NIS santri sebagai kata sandi, baru divalidasi tidak kosong, belum verifikasi akun; data masih contoh di `lib/data/dummy_data.dart`).
- Konfirmasi/penyelesaian pembayaran di dalam aplikasi (saat ini alur berhenti di instruksi).
- Nomor rekening resmi Bank Al-Amien (masih teks placeholder "menyusul").
- Ikon aplikasi kustom (masih ikon template Flutter) dan build iOS (perlu Mac + Xcode).
- Pengujian visual (screenshot) per halaman di HP/tablet/desktop terang & gelap.

Cara melanjutkan: buka folder ini di VS Code/terminal, jalankan `flutter run -d chrome`
untuk preview, atau `flutter devices` untuk device Android yang terhubung.
