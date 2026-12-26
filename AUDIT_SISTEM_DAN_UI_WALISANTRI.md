# Audit Sistem dan UI/UX WaliSantri — Persiapan Visual Refresh

> **Sifat dokumen:** audit & dokumentasi saja. Tidak ada perubahan source code,
> dependency, konfigurasi, atau asset yang dilakukan untuk menyusun dokumen ini.
> Dokumen ini adalah satu-satunya file baru yang dibuat pada tahap ini.
>
> **Tanggal audit:** 25 Desember 2026 · **Commit acuan:** `a02812a` (branch `main`, sinkron dengan `origin/main`)
> **Target refresh yang dibatasi:** "Premium Islamic Soft UI with 3D Clay Illustration" —
> visual saja, struktur layout/fitur/routing/logic tidak berubah (rincian §14 & §17).

---

## 1. Executive summary

- WaliSantri adalah aplikasi Flutter (**Flutter 3.35.5 / Dart 3.9.2**, Material 3)
  untuk orang tua/wali santri Pondok Al-Amien, berbasis **data dummy lokal**
  (`lib/data/dummy_data.dart`) — **belum ada backend/API, HTTP client, atau
  penyimpanan persisten sama sekali** (terverifikasi: `pubspec.yaml` hanya punya
  `cupertino_icons`; tidak ada `http`/`dio`/`shared_preferences`).
- Navigasi berbentuk **shell 5 tab** (`IndexedStack` + bottom bar melayang kustom):
  Dashboard, Akademik, Bayar, History, Pengaturan — diawali alur
  **Splash → Login → MainShell**. Satu-satunya halaman push-stack adalah detail
  absensi per mata pelajaran di dalam `akademik_screen.dart`.
- **Design system sudah terpusat sebagian besar** di `lib/app/app_theme.dart`
  (token `AppColors`/`AppSpacing`/`AppRadius`/`AppShadows`/`AppBreakpoints` + `ThemeData`)
  dan widget reusable di `lib/widgets/common_widgets.dart`
  (`AppCard`, `IconTile`, `SectionTitle`, `SoftTag`, `StatusChip`, `PrimaryButton`).
  Palet saat ini sudah forest/emerald + lime accent + ivory, cukup dekat dengan
  arah desain yang diinginkan. Kelemahan utama visual saat ini bukan palet,
  melainkan: **belum ada ilustrasi/ikon 3D** (folder `assets/images/characters/`
  ada tetapi **kosong**), inkonsistensi styling hardcode yang tersebar
  (banyak `TextStyle` inline, radius/shadow literal duplikat antar-layar), dan
  ikon Material outline generik di semua permukaan.
- **Dashboard** (prioritas refresh) strukturnya: header gradien hero berisi
  sapaan wali + tagihan terdekat (nominal beranimasi), ditimpa kartu menu cepat
  putih (overlap `-28dp`), lalu Kartu Santri Digital ringkas, Ringkasan Akademik
  2 kartu bento (kehadiran + rata-rata nilai), dan Pengumuman. Detail baris
  per baris ada di §8–§9.
- Working tree **bersih untuk file tracked**; hanya 3 file untracked
  (2 gambar referensi + `package-lock.json`). Riwayat redesign sebelumnya
  tercatat dalam 2 commit (`c07fb8a`, `a02812a`) — lihat §12.
- Verifikasi audit: `flutter analyze` → **No issues found**;
  `flutter test` → **6 widget test lulus semua**
  (catatan: `README.md` masih menyebut "3 test" dan beberapa nilai warna lama —
  sudah basi dibanding kode aktual, lihat §10.5).

---

## 2. Profil aplikasi

| Aspek | Fakta (dari source code) |
|---|---|
| Nama aplikasi | **WaliSantri**, package `wali_santri`, app label "WaliSantri" (`pubspec.yaml:1-2`, judul MaterialApp di `lib/main.dart:30`) |
| Deskripsi resmi | "aplikasi orang tua/wali santri (dashboard, data akademik, pembayaran Bank Al-Amien/Cash, riwayat, pengaturan)" (`pubspec.yaml:2`) |
| Tujuan | Wali memantau santri: identitas santri, tagihan & pembayaran (Akademik/Dapur via Bank Al-Amien atau Cash), kehadiran per mapel & jadwal, riwayat pembayaran |
| Target pengguna | Orang tua/wali santri pondok (diasumsikan Android/iOS; folder `android/`, `ios/`, `web/` ada — web dipakai untuk preview cepat, `README.md:46`) |
| Identitas pemilik | Pondok Al-Amien — logo `assets/images/logo-al-amien.webp` (dipakai splash & login), metode bayar "Bank Al-Amien" |
| Versi | `1.0.0+1` (`pubspec.yaml:19`) |
| Fase | Kerangka UI berfungsi dengan data contoh; **belum produksi** (belum backend, belum ikon aplikasi kustom — `README.md:97-101`) |

**Batas yang relevan untuk refresh:** model data `Santri` tidak punya field
jenis kelamin (`lib/data/dummy_data.dart:18-45`) — karakter santri perempuan
tidak bisa dipilih otomatis dari data saat ini (§15).

---

## 3. Arsitektur dan teknologi

### 3.1 Stack

| Komponen | Nilai | Bukti |
|---|---|---|
| Framework | Flutter **3.35.5** stable (revision `ac4e799d237041cf905519190471f657b657155a`) | output `flutter --version` lokal; `.metadata` |
| Bahasa/SDK | Dart **3.9.2**, constraint `^3.9.2` | `pubspec.yaml:21-22` |
| UI toolkit | Material 3 (`useMaterial3: true`) | `lib/app/app_theme.dart:174` |
| Font | **Plus Jakarta Sans** lokal (400/500/600/700/800) | `pubspec.yaml:68-80`, file di `assets/fonts/` |
| Dependency runtime | hanya `cupertino_icons: ^1.0.8` | `pubspec.yaml:36` |
| Dev dependency | `flutter_test`, `flutter_lints: ^5.0.0` | `pubspec.yaml:38-47` |
| Lintas platform | Android, iOS, Web (folder ketiganya tersedia) | struktur root |

### 3.2 Arsitektur (aktual, bukan pola formal)

```
lib/
├── main.dart                  # entry point + state fase aplikasi (splash/login/shell, dark mode)
├── app/app_theme.dart         # design token + ThemeData terang/gelap   (314 baris)
├── data/dummy_data.dart       # model + data contoh const               (367 baris)
├── screens/
│   ├── splash_screen.dart     # animasi logo Al-Amien                   (325 baris)
│   ├── login_screen.dart      # form nama wali + NIS                    (369 baris)
│   ├── main_shell.dart        # Scaffold: AppBar + IndexedStack 5 tab   (129 baris)
│   ├── dashboard_screen.dart  # beranda                                 (936 baris)
│   ├── akademik_screen.dart   # profil, bayar akademik, jadwal, kehadiran, nilai CS (1760 baris)
│   ├── payment_screen.dart    # alur bayar 2 tahap                       (658 baris)
│   ├── history_screen.dart    # riwayat + filter                        (256 baris)
│   └── settings_screen.dart   # profil wali, preferensi, bantuan, keluar (242 baris)
└── widgets/
    ├── common_widgets.dart    # AppCard, IconTile, SectionTitle, SoftTag, StatusChip, PrimaryButton (243 baris)
    └── modern_bottom_bar.dart # bottom bar bubble animasi kustom        (347 baris)
```

- **Pola:** feature-screen monolitik per file, state lokal `StatefulWidget` +
  `setState`, komunikasi antar-layar lewat **callback props** (`onGoToTab`,
  `onBayarAkademik`, `onDarkModeChanged`, `onLogout`, `onLogin`, `onFinished`).
  Tidak ada service/repository layer, tidak ada DI.
- **State management:** murni `StatefulWidget`/`setState` (terhitung 32+
  pemakaian `setState`); **tidak ada** Provider/Bloc/Riverpod/GetX/ValueNotifier.
  State global hanya: `_isDarkMode`, `_showSplash`, `_isLoggedIn` di
  `_WaliSantriAppState` (`lib/main.dart:19-25`) — **tidak dipersistensikan**
  (tidak ada storage lokal), jadi dark mode selalu mulai dari terang.
- **Routing:** tidak ada named-route/`go_router`. Tiga mekanisme:
  1. `MaterialApp.home` berupa ternary fase (`main.dart:35-43`): Splash → Login → MainShell.
  2. Tab `IndexedStack` + indeks (`main_shell.dart:100-121`) — semua tab tetap
     hidup di memori; pintasan kategori Akademik→Bayar memakai counter
     `permintaanKategori` (`main_shell.dart:35-56`).
  3. Satu `Navigator.push(MaterialPageRoute)` imperatif ke detail absensi
     (`akademik_screen.dart:1205-1215`), kelasnya privat di file yang sama.
  Dialog (`AlertDialog`) dan `SnackBar` untuk aksi belum-nyata.
- **Sumber data:** konstanta `*Contoh` di `dummy_data.dart`
  (`santriContoh`, `tagihanContoh` 3 item, `riwayatContoh` 6 item,
  `jadwalContoh` 4 mapel, `kehadiranPerMapelContoh`, `nilaiContoh` 5 mapel).
  File itu sendiri menandai `TODO` migrasi API SAS (`dummy_data.dart:1-6`).
- **Backend/API:** tidak ada. Tidak ada package HTTP, tidak ada base URL,
  tidak ada model JSON/`fromJson`.
- **Autentikasi:** placeholder. Login = nama wali + NIS santri sebagai
  "kata sandi" (tersamar, bisa diintip), divalidasi **hanya tidak kosong**
  (`login_screen.dart:42-60`); tidak ada pendaftaran, tidak ada sesi/token.
  Logout dari Pengaturan hanya mem-flip bool `_isLoggedIn` (`main.dart:41`).
- **Test:** `test/widget_test.dart` (311 baris) — 6 `testWidgets` mencakup
  navigasi 5 tab, alur kategori Dapur, responsivitas 360px/1280px, dark mode,
  kartu Coming Soon nilai, dan alur splash→login→logout. Semua lulus saat audit.

---

## 4. Struktur folder project

```
WaliSantri/
├── lib/                      (13 file Dart, ±6.038 baris termasuk total ganda wc — lihat §1)
├── assets/
│   ├── fonts/                5× PlusJakartaSans-*.ttf (±29 KB/berkas)
│   └── images/
│       ├── logo-al-amien.webp         (960×960, 19 KB) — dipakai splash+login
│       ├── contohlogin.jpg            (1080×1080, 58 KB) — referensi desain login, tracked, TIDAK dideklarasikan/dipakai kode
│       ├── characters/                (FOLDER KOSONG — target ilustrasi 3D hasil refresh)
│       ├── bottonbar.jpg              (1200×2241, 135 KB) — untracked, referensi bottom bar, tidak dipakai
│       └── Tangkapan Layar 2026-12-25 pukul 15.29.31.png (760×1638, 835 KB) — untracked, screenshot referensi
├── android/ ios/ web/        template platform Flutter standar
├── test/widget_test.dart
├── pubspec.yaml / pubspec.lock / analysis_options.yaml (flutter_lints)
├── README.md                 (buku catatan project — sebagian sudah basi, lihat §10.5)
├── DOKUMENTASI_UI_UX_WEBSITE.md   (audit versi sebelumnya, sebelum pergantian palet)
├── PROMPT_DESAIN_UNTUK_CHATGPT.md (prompt desain versi sebelumnya)
└── AUDIT_SISTEM_DAN_UI_WALISANTRI.md  ← dokumen ini
```

- Ikon launcher Android/iOS/web masih **template bawaan Flutter**
  (`README.md:100`; berkas `ic_launcher.png`/`Icon-App-*.png` berukuran template).
- Tidak ada folder `images/` di root; semua gambar di `assets/images/`.
  Peringatan di `pubspec.yaml:82-86` sudah mengantisipasi file karakter 3D
  menyusul di `assets/images/characters/*.png` — **jangan deklarasikan sebelum file ada**.

---

## 5. Daftar fitur dan status implementasi

| # | Fitur | Status | Bukti / catatan |
|---|---|---|---|
| 1 | Splash logo Al-Amien beranimasi (±2,35 dtk, ketuk untuk lewati) | ✅ Berfungsi lokal | `splash_screen.dart` |
| 2 | Login nama wali + NIS (validasi tidak kosong, tampil/sembunyi sandi, "Lupa NIS?") | ⚠️ Placeholder | `login_screen.dart:42-71`; belum verifikasi backend; "Lupa NIS?" hanya SnackBar |
| 3 | Dashboard: header sapaan+tagihan, menu cepat, kartu santri, ringkasan, pengumuman | ✅ Berfungsi lokal (data dummy) | `dashboard_screen.dart` |
| 4 | Profil santri + pembayaran Akademik di tab Akademik | ✅ Berfungsi lokal (data dummy) | `akademik_screen.dart:136-263` |
| 5 | Jadwal hari ini (timeline mobile / grid 2 kolom ≥600px) | ✅ Berfungsi lokal | `akademik_screen.dart:454-695` |
| 6 | Kehadiran bulan ini + per mapel + detail per tanggal + filter Hadir/Izin/Sakit | ✅ Berfungsi lokal | `akademik_screen.dart:704-1537` |
| 7 | Nilai terakhir / Rapor | 🚫 **Coming Soon** (kartu + tombol "Ingatkan Saya" → SnackBar) | `akademik_screen.dart:1539-1694`. Catatan: data `nilaiContoh` **tetap dipakai** untuk kartu rata-rata nilai di Dashboard (`dashboard_screen.dart:676-680,738-749`) meski daftar nilainya belum ada |
| 8 | Bayar: pilih kategori Akademik/Dapur → centang tagihan → Bank Al-Amien/Cash + instruksi | ✅ Berfungsi lokal; alur berhenti di instruksi (tanpa konfirmasi bayar) | `payment_screen.dart`; nomor rekening masih teks "menyusul" (`:586-587`) |
| 9 | History: total lunas + filter Semua/Lunas/Menunggu + empty state | ✅ Berfungsi lokal | `history_screen.dart` |
| 10 | Pengaturan: profil wali (dialog "belum terhubung"), toggle notifikasi (state lokal saja), **mode gelap berfungsi**, Bahasa/Bantuan/Tentang (dialog placeholder), Keluar (konfirmasi → login) | ✅/⚠️ Campuran | `settings_screen.dart:28-67` |
| 11 | Notifikasi (ikon lonceng AppBar, badge "2") | ⚠️ Placeholder — SnackBar "Belum ada notifikasi baru (data contoh)" | `main_shell.dart:66-94`. **Tidak ada halaman notifikasi terpisah** |
| 12 | Bottom bar bubble melayang beranimasi (hop sinus + bounce) | ✅ Berfungsi | `modern_bottom_bar.dart` |
| 13 | Dark mode seluruh aplikasi | ✅ Berfungsi (tidak persisten) | `main.dart:20,32-34` |

---

## 6. Daftar halaman dan navigasi

Total **8 layar** (7 halaman + 1 halaman detail push). Tidak ada halaman di luar daftar ini.

| Layar | File | Kelas utama | Cara mencapai | AppBar shell? |
|---|---|---|---|---|
| Splash | `lib/screens/splash_screen.dart` | `SplashScreen` | fase awal (`main.dart:36`) | — (layar penuh sendiri) |
| Login | `lib/screens/login_screen.dart` | `LoginScreen` | setelah splash; setelah logout | — |
| Dashboard | `lib/screens/dashboard_screen.dart` | `DashboardScreen` | tab 0, `onGoToTab` | Ya — judul "Dashboard" |
| Data Akademik | `lib/screens/akademik_screen.dart` | `AkademikScreen` | tab 1 | Ya — "Data Akademik" |
| Bayar/Pembayaran | `lib/screens/payment_screen.dart` | `PaymentScreen` | tab 2; pintasan dari Akademik & Dashboard | Ya — "Pembayaran" |
| History | `lib/screens/history_screen.dart` | `HistoryScreen` | tab 3 | Ya — "History" |
| Pengaturan | `lib/screens/settings_screen.dart` | `SettingsScreen` | tab 4 | Ya — "Pengaturan" |
| Detail Absensi Mapel | di file yang sama dgn Akademik | `_DetailAbsensiMapelScreen` (privat) | ketuk baris mapel (`Navigator.push`) | AppBar sendiri "Absensi {mapel}" |

**Shell (`main_shell.dart`):** `Scaffold` dengan `AppBar` transparan (judul tab
aktif + tombol notifikasi ber-badge "2" di kanan, radius 16, border
`outlineVariant`) dan `body` dibatasi `maxWidth: 760` dengan `IndexedStack`.
Label tab bottom bar: Dashboard, Akademik, **Bayar**, History, Pengaturan
(judul AppBar memakai "Data Akademik"/"Pembayaran" — label dan judul memang
berbeda, pertahankan apa adanya).

**Relasi antar-halaman penting (jangan diubah saat refresh):**
Dashboard header → tab Bayar (`onGoToTab(2)`) & tab Akademik; Kartu Santri
Ringkas → tab Akademik; Akademik tombol bayar → tab Bayar + kategori Akademik
terpilih (`_bukaBayarAkademik`, `main_shell.dart:50-56`); Bayar → History;
Pengaturan Keluar → Login.

---

## 7. Analisis setiap halaman

### 7.1 Splash — `lib/screens/splash_screen.dart` (`SplashScreen`, 325 baris)

- **Tujuan:** tayangan pembuka beranimasi; selesai → `onFinished` → Login.
- **Layout atas→bawah:** latar `gradientSantri` + ornamen arch/lingkaran
  `Positioned` → `Center` → logo 168×168 (radius 32, shadow ganda) → "Al-Amien"
  42sp w800 letterSpacing menyempit 7→0 → garis lime 56×4 melebar → "WALI SANTRI"
  13sp spasi 4 → progress bar 140×4 (`:182-317`).
- **Interaksi:** ketuk layar = lewati (`GestureDetector`, `:128-129`); animasi
  satu `AnimationController` 2300ms dengan interval bertingkat (`:47-101`),
  timer 2350ms + fade-out 320ms (`:106-117`).
- **Data:** hanya asset logo. **Responsif:** padding horizontal 32 tetap; logo
  tetap 168dp di semua lebar (**belum terverifikasi** di layar sangat pendek).

### 7.2 Login — `lib/screens/login_screen.dart` (`LoginScreen`, 369 baris)

- **Tujuan:** masuk dengan nama wali + NIS santri; tanpa pendaftaran.
- **Layout:** hero gradien tinggi 230 (158 bila layar <760px tinggi) radius
  bawah 32 + ornamen arch/lingkaran → logo 104×104 menimpa batas hero
  (`Positioned bottom: -52`, `:194-217`) → wordmark "WaliSantri" + subjudul →
  form maks 440px: judul "Selamat datang kembali", field bergaris bawah
  (bukan kotak — mengecualikan `InputDecorationTheme` umum, `:73-94`),
  toggle visibilitas NIS, "Lupa NIS?", tombol LOGIN pill penuh.
- **Responsif:** kontainer luar maks 760; `compact` berdasarkan tinggi layar
  (`:113-114`) agar tombol tetap terlihat tanpa scroll di HP pendek.
- **Status:** validasi tidak-kosong saja (`:42-60`).

### 7.3 Dashboard — `lib/screens/dashboard_screen.dart` (936 baris)

Diringkas di sini; analisis deterministik per baris ada di §8.

- **Susunan:** `_HeaderSantri` (sapaan + tagihan terdekat) → `_MenuCepat`
  (4 menu, overlap) → `_KartuSantriRingkas` → judul "Ringkasan akademik" →
  `_RingkasanAkademik` (2 kartu) → `_Pengumuman`.
- **Interaksi:** tombol "Pilih Cara Bayar" → tab Bayar; menu cepat → tab
  1/2/3/4; kartu santri & "Lihat Profil" → tab Akademik. Nominal tagihan
  menghitung naik 1200ms tiap Dashboard terlihat (`:209-226`); kartu ringkasan
  beranimasi saat masuk viewport saat scroll (`_periksaVisibilitas`, `:60-78`).
- **Sumber data:** `tagihanContoh.first`, `santriContoh`, `nilaiContoh`,
  konstanta kehadiran. Pengumuman **hardcoded string** di widget
  (`:891-931`) — bukan dari data dummy.

### 7.4 Data Akademik — `lib/screens/akademik_screen.dart` (1760 baris, file terbesar)

- **Urutan section:** `_HeaderSantri` hero profil (avatar inisial ber-border
  lime, chip kelas/TA/asrama, kotak wali kelas & tahun ajaran, `:265-393`) →
  `_PembayaranAkademik` (daftar tagihan akademik + total + tombol ke tab Bayar) →
  `_JadwalHariIni` → `_KehadiranBulanIni` → `_ComingSoonNilai`.
- **Kehadiran adalah subsistem terkompleks:** lingkaran `CircularProgressIndicator`
  104/118dp + legenda beranimasi + bar segmentasi (`LayoutBuilder`, `:884-927`) +
  baris per mapel yang bisa diketuk → `_DetailAbsensiMapelScreen`
  (header gradien, 3 kotak ringkasan, `ChoiceChip` filter horizontal, daftar
  tanggal dengan `SoftTag` status, empty state ikon 48dp `:1390-1410`).
- **Responsif:** ≥600px jadwal & kehadiran per mapel jadi 2 kolom manual
  `Row`+`Expanded` (bukan `GridView`); <600px timeline vertikal.
  `isWide` dihitung dari `LayoutBuilder` (`:90-95`).
- **Coming Soon hanya Nilai** — penegasan berulang di komentar kode
  (`:7-10`, `:120-123`); Pembayaran/Jadwal/Kehadiran bukan Coming Soon.

### 7.5 Bayar — `lib/screens/payment_screen.dart` (`PaymentScreen`, 658 baris)

- **Alur 2 tahap:** (1) dua kartu kategori bersampingan — Akademik (`school`)
  & Dapur (`restaurant`), tinggi disamakan `IntrinsicHeight` (`:119-144`);
  (2) setelah kategori dipilih: daftar `CheckboxListTile` tagihan belum dibayar
  (default yang pertama tercentang, `:72-78`), tombol "Ganti",
  dua `_KartuPilihan` metode (Bank Al-Amien `account_balance`, Cash `money`),
  lalu `_TotalDanInstruksi` — kartu gradien hero berisi total, chip metode,
  dan 3 langkah instruksi bernomor (`_Instruksi`, `:576-658`).
- **Tanpa QR code/QRIS sama sekali** — keputusan produk eksplisit di komentar
  (`:7-8`). State animasi pilihan memakai `AnimatedContainer` 200ms (`:290-303`).
- **Empty/zero state:** total 0 → teks "Pilih minimal satu tagihan…" (`:553-558`).
  Belum memilih kategori → banner petunjuk emerald tipis (`:146-172`) —
  ini kandidat baik untuk ilustrasi tangan menunjuk (§15), tanpa mengubah Row isinya.

### 7.6 History — `lib/screens/history_screen.dart` (`HistoryScreen`, 256 baris)

- **Layout:** kartu gradien hero "Total sudah dibayar" (ikon `verified` dalam
  kotak kaca 48dp) → baris `ChoiceChip` filter horizontal (Semua/Lunas/Menunggu
  + hitungan) → satu `Card` berisi daftar `_BarisRiwayat`
  (kotak ikon status 44dp radius 16, label, tanggal•metode, nominal + `StatusChip`),
  atau empty state ikon 48dp + teks (`:150-164`).
- **Data:** `riwayatContoh` difilter lokal (`:27-35`). Tidak ada aksi ketuk baris.

### 7.7 Pengaturan — `lib/screens/settings_screen.dart` (`SettingsScreen`, 242 baris)

- **Layout:** kartu profil wali (avatar lingkaran gradien ikon `person` 56dp)
  → section Akun (`_MenuTile` Profil wali santri → dialog placeholder) →
  Preferensi (2 `SwitchListTile`: Notifikasi pembayaran — state lokal saja;
  Mode gelap — terhubung ke `main.dart`) → Bantuan & Informasi
  (Bahasa/Bantuan/Tentang → dialog yang sama) → tombol Keluar merah lembut
  → dialog konfirmasi → `onLogout`.
- **Catatan:** tidak ada halaman profil, bahasa, atau bantuan sungguhan;
  halaman bukan target refresh kecuali styling tile/ikon (§14).

### 7.8 Detail Absensi Mapel — kelas privat di `akademik_screen.dart` (`:1220-1438`)

Halaman push satu-satunya; `AppBar` standar "Absensi {mapel}", body maks 760.
Header gradien + ringkasan Hadir/Izin/Sakit + filter chip + daftar per tanggal
(`_BarisAbsensiHarian`: kotak ikon 44dp radius 16 + `SoftTag` status).
Kembali via tombol back AppBar (`Navigator.pop`, teruji di widget test).

---

## 8. Analisis dashboard secara mendetail

File: **`lib/screens/dashboard_screen.dart`** (936 baris).
Kelas: `DashboardScreen` (publik, `:7-24`) → `_DashboardScreenState` (`:26-152`),
`_Entrance` (`:155-176`), `_HeaderSantri`/`_HeaderSantriState` (`:184-498`),
`_KartuSantriRingkas` (`:503-586`), `_MenuCepat` (`:590-650`),
`_RingkasanAkademik`/`_RingkasanAkademikState` (`:657-756`), `_StatCard` (`:760-842`),
`_Pengumuman` (`:846-936`).

### 8.1 Struktur & susunan section (atas → bawah)

`build()` (`:80-152`) membungkus **satu `ListView`** (bukan `CustomScrollView`)
dengan `NotificationListener<ScrollNotification>` untuk animasi berbasis viewport:

1. `_Entrance(_HeaderSantri)` — hero gradien penuh lebar, **tanpa padding horizontal**.
2. `_MenuCepat` dibungkus `Transform.translate(Offset(0,-28))` + `Padding`
   horizontal → kartu putih **menimpa** 28dp bagian bawah hero (`:110-118`).
3. `Padding(horizontal)` → `Column(stretch)`:
   `_KartuSantriRingkas` (`:125-129`) → `SizedBox(24)` → `SectionTitle`
   "Ringkasan akademik" → `_RingkasanAkademik` → `SizedBox(24)` →
   `_Pengumuman` (`SectionTitle` "Pengumuman" + kartu promo + `AppCard` ListTile).

Padding halaman: `horizontal = width >= 600 ? 28.0 : 20.0` dari `LayoutBuilder`
(`:82-85`); `ListView.padding` hanya bawah 32 (`:99`). Konten keseluruhan sudah
dibatasi induknya `maxWidth: 760` (`main_shell.dart:98-99`).

### 8.2 Widget tree (reprentasi teks)

```
DashboardScreen (Stateful, isVisible, onGoToTab)
└─ LayoutBuilder  [horizontal = 20 (mobile) / 28 (≥600px)]
   └─ NotificationListener<ScrollNotification>  [picu _periksaVisibilitas saat scroll]
      └─ ListView(controller: _scrollController, padding bawah 32)
         ├─ _Entrance (fade+slide-up 350ms)
         │  └─ _HeaderSantri (tagihan = tagihanContoh.first, isVisible, onBayar→tab2, onLihatProfil→tab1)
         │     └─ ClipRRect(radius bawah saja 32)
         │        └─ Container(gradient: gradientSantri deepGreen→forest→emerald)
         │           └─ Stack
         │              ├─ Positioned(top:-80,right:-30) arсh border putih 0.14  (220×300, radius atas 130)
         │              ├─ Positioned(bottom:-70,left:-30) lingkaran accentTeal 0.20 (150×150)
         │              └─ Padding(20, 18, 20, 54)          ← 54 bawah = ruang overlap menu cepat
         │                 └─ Column
         │                    ├─ Row rekruitmen
         │                    │  ├─ Container lingkaran 46×46 (putih 0.16, border 0.35) → inisial wali 15sp w800
         │                    │  ├─ SizedBox 12
         │                    │  └─ Expanded(Column: "Assalamu'alaikum," 12.5sp → namaWali 16sp w800, 1 baris ellipsis)
         │                    ├─ SizedBox 22
         │                    └─ JIKA tagihan != null:
         │                       ├─ "TAGIHAN TERDEKAT" 11sp ls1.6 limeAccent w700
         │                       ├─ SizedBox 6 · nominal beranimasi 34sp w800 (1200ms, easeOut) → formatRupiah(...)
         │                       ├─ SizedBox 10 · chip pill warningBg: dot 7px warning + "Belum dibayar" 12sp warningText
         │                       ├─ SizedBox 10 · "{label} • {kategori}" 14sp w600 putih, tengah
         │                       ├─ SizedBox 4 · "Jatuh tempo …" 13sp w500 putih 0.78
         │                       ├─ SizedBox 16 · FilledButton.icon(limeAccent bg, deepGreen fg, minH 44) "Pilih Cara Bayar" → tab 2
         │                       └─ JIKA tagihan == null (fallback):
         │                          └─ nama santri 26sp w800 · "NIS • Kelas • TA" 13sp · tombol "Lihat Profil" → tab 1
         ├─ Transform.translate(0,-28)
         │  └─ Padding(horizontal)
         │     └─ _Entrance └─ _MenuCepat
         │        └─ Container(surface, radius AppRadius.card=24, border outlineVariant, shadow AppShadows.card)
         │           padding v18 h8 └─ Row(4× Expanded InkWell radius 18)
         │              └─ Column: Icon 26 forest/primary · SizedBox 8 · label 12sp w600
         │                 [Akademik→1, Bayar→2, History→3, Pengaturan→4]
         └─ Padding(horizontal) └─ Column(stretch)
            ├─ _Entrance └─ _KartuSantriRingkas(AppCard padding 16, onTap→tab1)
            │  └─ Row: Container lingkaran gradien 52×52 (inisial santri 17sp)
            │     · SizedBox 12 · Expanded(Column: "KARTU SANTRI DIGITAL" 10.5sp ls1.1 primaryDark
            │     ·                nama 16sp w800 ellipsis · "NIS…•Kelas…•TA" 12.5sp muted)
            │     · SizedBox 8 · TextButton "Lihat Profil" (minH 36)
            ├─ SizedBox 24
            ├─ SectionTitle(icon fact_check_outlined, "Ringkasan akademik")   [IconTile 34 + judul titleMedium w800]
            ├─ _Entrance └─ _RingkasanAkademik(key GlobalKey, playTrigger)
            │  └─ AnimatedBuilder(1300ms: hadir Interval 0–0.7, nilai 0.25–0.95)
            │     └─ IntrinsicHeight └─ Row(stretch)
            │        ├─ Expanded → _StatCard(sage tint softSage #DDEBD9, ikon calendar_month_outlined,
            │        │             nilai "92%" 28sp, "Kehadiran bulan ini", "22 hari hadir", progress forest)
            │        ├─ SizedBox 12
            │        └─ Expanded → _StatCard(softLime #EAF2CD, ikon emoji_events_outlined,
            │                      nilai "86,6" 28sp, "Rata-rata nilai", "5 mata pelajaran", progress emerald)
            │        (_StatCard = AppCard tint padding16: kotak ikon 38 radius12 putih 0.65 · 12 · nilai · label · sub 12sp · bar 6dp pill)
            ├─ SizedBox 24
            └─ _Entrance └─ _Pengumuman
               ├─ SectionTitle(campaign_outlined, "Pengumuman")
               ├─ ClipRRect(radius large 28) → Container(gradientSantri) → Stack
               │  ├─ Positioned lingkaran limeAccent 0.20 (130, top-30 right-20)
               │  ├─ Positioned lingkaran putih 0.07 (120, bottom-50 right40)
               │  └─ Padding 22 → "Pembayaran SPP Desember" 20sp w800 · isi 14sp*1.45 putih 0.78
               └─ SizedBox 12 · AppCard(py8) → ListTile(IconTile event 40, "Pertemuan wali santri", subjudul tanggal)
```

### 8.3 Ukuran, spacing, warna, radius, shadow per komponen

| Komponen (baris) | Ukuran/posisi | Spacing | Warna | Radius | Shadow/border |
|---|---|---|---|---|---|
| Header hero (`:247-253`) | lebar penuh ListView (di luar padding 20/28) | padding dalam `fromLTRB(20,18,20,54)` (`:289`) | `gradientSantri`: `#043D2D → #064E3B → #059669`, `topLeft→bottomRight`, stops 0/0.55/1 (`app_theme.dart:56-61`) | bawah saja 32 (`ClipRRect:248-251`) | tidak ada (rata dengan tepi) |
| Ornamen arch header (`:257-274`) | `Positioned(-80,-30)`, 220×300 | di belakang teks (anak `Stack` pertama) | border putih α0.14 1.5dp | atas 130 | — |
| Lingkaran header (`:275-286`) | 150×150 `bottom:-70,left:-30` | — | `accentTeal #0F766E` α0.20 | lingkaran | — |
| Avatar wali (`:294-314`) | 46×46 lingkaran | Row, gap 12 ke teks | fill putih α0.16, border putih α0.35 1.5dp | lingkaran | — |
| Nominal tagihan (`:357-372`) | teks tengah 34sp | antar-elemen 6/10/10/4/16 | putih, `formatRupiah` hasil animasi hitung 0→nominal (`_countAnim`, Interval 0–0.8 dari controller 1200ms) | — | — |
| Chip "Belum dibayar" (`:374-405`) | pill `h12 v6` | dot 7px + gap 7 | bg `warningBg #FCEFD4`, dot `warning #E8A23A`, teks `warningText #9A6527` 12sp w700 | `AppRadius.pill` 999 | — |
| Tombol "Pilih Cara Bayar" (`:427-447`) | `minH 44`, padding h20 v11, ikon wallet 17 | — | bg `limeAccent #DDF478`, fg `deepGreen #043D2D`, teks 14sp w800 — **menimpa** `FilledButtonTheme` global (52dp/emerald/radius 20) | bawaan FilledButton (16 bawaan Material: **belum terverifikasi** visual — styleFrom di sini tidak menetapkan shape) | — |
| Menu cepat (`:605-612`) | `Expanded` ¼ lebar kartu; kartu digeser `-28` | padding kartu v18 h8; item gap vertikal 4 | surface putih; ikon 26 `forest` (gelap: `primary`); label 12sp w600 | kartu 24 (`AppRadius.card`), item 18 | `AppShadows.card`: forest α0.07 blur20 spread−8 offset(0,8); border `outlineVariant` |
| Kartu Santri Ringkas (`:510-584`) | baris penuh; avatar 52×52 | padding kartu 16; gap 12 & 8 | kartu `AppCard` putih; avatar gradien `gradientPrimary` emerald→forest (`app_theme.dart:64-68`) | kartu 24 | `AppShadows.card` via `AppCard` |
| Kartu statistik (`:784-841`) | 2 kolom sama lebar `IntrinsicHeight+Row(stretch)`; isi kolom mulai kiri | padding 16; gap ikon→angka 12; angka→bar 12 | tint `softSage #DDEBD9` / `softLime #EAF2CD`; kotak ikon putih α0.65 (gelap α0.10); angka `deepGreen` 28sp w800 ls−0.5 | kartu 24 (dari `AppCard`), kotak ikon 12, bar pill | **tanpa shadow** — `AppCard` mematikan shadow bila `tint != null` (`common_widgets.dart:204`) |
| Progress bar statistik (`:826-837`) | tinggi 6 | — | track putih α0.65 (gelap α0.15); isi `forest` / `emerald` | pill (ClipRRect 999) | — |
| Kartu promo Pengumuman (`:855-914`) | lebar penuh | padding dalam 22 | `gradientSantri` sama dengan hero | 28 (`AppRadius.large`) via `ClipRRect` | tidak ada shadow eksplisit |
| ListTile pertemuan (`:916-932`) | lebar penuh | padding kartu v8 | `AppCard` putih; `IconTile` 40 | kartu 24 | shadow kartu standar |

### 8.4 Typography & ikon yang benar-benar dipakai di Dashboard

- Semua teks mewarisi Plus Jakarta Sans dari tema, tetapi **23 `TextStyle`
  inline baru** dibuat di file ini (terhitung) — ukuran dibatasi manual:
  34 (nominal), 28 (stat), 26 (fallback nama), 20 (pengumuman), 17/16/15/14/13/12.5/12/11/10.5.
  Bobot dominan w800/w700/w600. Hanya `SectionTitle` yang benar-benar memakai
  `textTheme.titleMedium`.
- Ikon semuanya `Icons.*_outlined` Material: `school`, `account_balance_wallet`,
  `history`, `settings`, `calendar_month`, `emoji_events`, `fact_check`,
  `campaign`, `event`. Tidak ada satu pun `Image.asset` di dashboard.

### 8.5 Bottom navigation (berlaku global, dirender oleh shell di bawah Dashboard)

`ModernBottomBar` (`lib/widgets/modern_bottom_bar.dart:18-259`): bar melayang
tinggi 78 (total widget 108), maks lebar 560, margin `SafeArea` 16/10.
Bubble aktif lingkaran **62dp** putih menonjol ke atas, berpindah dengan
animasi `_slide` 450ms mengikuti busur sinus `sin(πt)×26` + bounce skala
1→1.14→1 (480ms) (`:67-94,191-246`); ikon aktif *filled* 28dp di dalam bubble,
non-aktif *outlined* 24dp + label 11sp (w800 aktif / w500 non-aktif).
Urutan tetap: Dashboard, Akademik, Bayar, History, Pengaturan (`:48-58`).
**Di luar batas refresh** selain pewarnaan (§14) — struktur, ukuran slot,
dan animasi perpindahan tidak diubah.

### 8.6 Mekanisme responsive Dashboard

- `LayoutBuilder` hanya untuk memilih padding horizontal 20/28 (`:82-85`).
- **Tidak ada** perubahan jumlah kolom: ringkasan selalu 2 kolom, menu cepat
  selalu 4 kolom — bahkan di 320dp (berisiko sempit untuk angka 28sp; teruji
  aman di 360px oleh widget test, **belum terverifikasi** di 320px).
- `Stack`/`Positioned` hanya untuk ornamen; `Row`/`Column`/`Expanded` untuk
  semua susunan; **tidak ada `GridView`** di seluruh aplikasi.
- Animasi masuk `_Entrance` (350ms) membungkus tiap section; animasi
  ringkasan dipicu visibilitas viewport ala manual (`RenderBox.localToGlobal`,
  `:66-77`), bukan `VisibilityDetector`.

### 8.7 Cuplikan kode kunci (untuk konteks ChatGPT)

```dart
// lib/screens/dashboard_screen.dart:97-118 — ListView + overlap menu cepat
child: ListView(
  controller: _scrollController,
  padding: const EdgeInsets.only(bottom: 32),
  children: [
    _Entrance(child: _HeaderSantri(tagihan: tagihan, isVisible: widget.isVisible,
        onBayar: () => widget.onGoToTab(2), onLihatProfil: () => widget.onGoToTab(1))),
    Transform.translate(offset: const Offset(0, -28),   // kartu menimpa hero 28dp
      child: Padding(padding: EdgeInsets.symmetric(horizontal: horizontal),
        child: _Entrance(child: _MenuCepat(onGoToTab: widget.onGoToTab)))),
    ...
```

```dart
// lib/app/app_theme.dart:56-68 — gradasi hero & tombol
static const gradientSantri = LinearGradient(
  colors: [deepGreen, forest, emerald], stops: [0, 0.55, 1],
  begin: Alignment.topLeft, end: Alignment.bottomRight);
static const gradientPrimary = LinearGradient(
  colors: [emerald, forest], begin: Alignment.topLeft, end: Alignment.bottomRight);
```

---

## 9. (lanjutan §8) Catatan risiko layout Dashboard untuk refresh

1. **Overlap rapuh:** tinggi tumpang-tindih bergantung pada padding bawah hero
   tetap 54 (`dashboard_screen.dart:289`) dikurangi translate 28. Jika teks
   header bertambah tinggi (nama wali panjang sudah di-ellipsis 1 baris;
   label tagihan **tidak** dibatasi barisnya dan bisa wrap 2 baris), kartu
   menu tetap menempel di posisi yang sama karena `Transform` tidak mengubah
   layout — aman, tetapi ilustrasi baru di hero **tidak boleh** menambah
   tinggi kolom teks.
2. **Slot avatar 52dp** di Kartu Santri Ringkas adalah satu-satunya ruang
   "portret" di dashboard; mengganti container lingkaran gradien dengan gambar
   karakter harus mempertahankan kotak 52×52 yang sama (§15).
3. **Dua kartu statistik** tingginya disamakan `IntrinsicHeight`; ilustrasi
   yang ditempatkan di dalam `_StatCard` akan menambah tinggi **kedua** kartu
   sekaligus — hanya aman bila menggantikan kotak ikon 38dp yang sudah ada.
4. Hero memakai `ClipRRect` bawah-saja: ornamen `Positioned` negatif di dalam
   `Stack` sudah terbukti aman dan ter-clip; pola yang sama dapat dipakai
   untuk siluet masjid (§15) tanpa menyentuh `Column` isinya.

---

## 10. Design system saat ini

### 10.1 Sumber kebenaran

`lib/app/app_theme.dart` (314 baris) adalah pusat token. Komentar kepalanya
(`:3-6`) secara eksplisit melarang halaman hardcode warna sendiri, dan untuk
**warna** aturan itu dipatuhi: **tidak ada literal `Color(0x…)` di luar file
tema** (terverifikasi dengan pemindaian regex seluruh `lib/`); semua layar
memakai `AppColors.*`. Pengecualian kecil: `Colors.white/black/white70/white24/
transparent` generik dipakai bebas untuk teks di atas gradien dan scrim.

### 10.2 Palet (HEX aktual dari `AppColors`, `app_theme.dart:11-53`)

| Token | HEX | Peran |
|---|---|---|
| `forest` | `#064E3B` | forest green utama (teks/ikon aktif terang) |
| `emerald` (=`primary`) | `#059669` | emerald |
| `deepGreen` (=`primaryDeep`/`deepForest`) | `#043D2D` | hijau terdalam (awal gradien hero) |
| `softSage` | `#DDEBD9` | tint kartu kehadiran |
| `limeAccent` (=`lime`) | `#DDF478` | aksen lime terang (teks label & tombol di hero) |
| `softLime` (=`limeSoft`) | `#EAF2CD` | tint kartu nilai |
| `ivory` (=`background`) | `#F7F8F2` | latar halaman terang |
| `cardSurface` | `#FFFFFF` | permukaan kartu |
| `primaryText` (=`textDark`) | `#153C2D` | teks utama |
| `secondary` (=`textMuted`/`secondaryText`) | `#69796D` | teks sekunder |
| `borderColor` (=`border`) | `#E4E9E0` | border kartu/input |
| `primaryLight` | `#ECFDF5` | latar emerald sangat lembut (chip/tag terpilih) |
| `accentTeal` | `#0F766E` | lingkaran ornamen hero |
| `backgroundDark` / `cardDark` | `#0C1710` / `#15211A` | mode gelap |
| `success #10B981` · `successBg #D1FAE5` · `successText=forrest` | | status Lunas |
| `warning #E8A23A` · `warningBg #FCEFD4` · `warningText #9A6527` | | status Menunggu / Sakit |
| `error #DC2626` · `dangerText #9F1239` · `dangerBg #FFE4E6` | | bahaya/keluar |
| `infoText #075985` · `infoBg #E0F2FE` | | status Izin (kehadiran) |

Alias token lama (`primary`, `lime`, dst., `:27-41`) dipertahankan agar
halaman existing tidak perlu diubah — **refresh nantinya tinggal memakai
token inti baru** (`forest`, `softSage`, `limeAccent`, …) tanpa menyentuh alias.

### 10.3 Tipe, radius, spacing, shadow

- **Tema** (`buildAppTheme`, `:138-314`): `ColorScheme.fromSeed(emerald)` +
  override `surface`/`outlineVariant`; `scaffoldBackgroundColor` ivory /
  `#0C1710` gelap. `textTheme`: headlineMedium 28 w800, headlineSmall 25 w800,
  titleLarge 21 w800, titleMedium 16 w700, titleSmall 14 w700,
  bodyLarge 15, bodyMedium 14, bodySmall 12 muted, label 14/12/11.
  Letter-spacing negatif −0.5…−0.2 untuk judul.
- **Komponen tema terdefinisi:** AppBar (flat, ivory), CardTheme (radius 24,
  border, elevation 0), NavigationBarTheme (hanya relevan bila `NavigationBar`
  dipakai — **tidak dipakai**; bottom bar kustom), Filled/Outlined button
  (minH 52, radius 20 — tetapi banyak layar menimpa dengan styleFrom sendiri),
  Switch, Chip (pill), Checkbox (radius 8), ProgressIndicator (minH 6, pill),
  Divider, ListTile, InputDecoration (kotak radius 16 — **login mengecualikannya**
  dengan garis bawah).
- **Token spacing** (`AppSpacing`, `:72-85`): skala 4/8/12/16/20/24/32 +
  `pageHorizontal 16` (tidak dipakai konsisten — layar memakai literal 20/28),
  `pagePaddingMobile 20` / `pagePaddingTablet 28`.
- **Token radius** (`AppRadius`, `:87-96`): small 12, medium 16, card 24,
  large 28, nav 32, pill 999 — tetapi literal `12/14/16/18/20/28/6/8`
  tersebar di layar (terverifikasi per file pada §10.4).
- **Shadow** (`AppShadows`, `:99-119`): `card()` forest α0.07 blur20
  spread−8 offset(0,8); `hero()` deepGreen α0.28 blur26 spread−10 offset(0,14).
  Namun hero manual di Akademik/Pembayaran/History menulis ulang shadow
  sejenis secara literal (`primaryDeep α0.25–0.28, blur 24–26`) bukannya
  memakai `AppShadows.hero()`.
- **Gradien:** hanya dua token (`gradientSantri`, `gradientPrimary`) — dipakai
  konsisten untuk semua hero/tombol/kartu promo.
- **Animasi tersedia:** `_Entrance` fade+naik 350ms; count-up nominal 1200ms;
  count-up ringkasan 1300ms; `AnimatedContainer` 200ms pada kartu pilihan
  pembayaran; animasi bubble bottom bar; animasi bertingkat splash/kehadiran.
  Tidak ada `Hero`/`AnimatedSwitcher`/transisi rute khusus (`MaterialPageRoute`
  standar).
- **Breakpoint** (`AppBreakpoints`, `:122-133`): tablet 600, desktop 1024;
  `isMobile/isDesktop` tersedia, `isDesktop` **tidak dipakai di layar mana pun**
  (desktop ditangani oleh `maxWidth` 760/560, bukan breakpoint).

### 10.4 Seberapa terpusat stylingnya? (penilaian jujur)

| Aspek | Terpusat? | Bukti |
|---|---|---|
| Warna (token) | ✅ Sepenuhnya | 0 literal `Color(0x…)` di luar `app_theme.dart` |
| Gradien | ✅ | 2 token dipakai di semua hero |
| Radius kartu/besar/pill | ⚠️ Sebagian | token ada, tetapi ±literal 12/14/16/18/20/28 tertulis di 8 file layar |
| Shadow kartu | ⚠️ Sebagian | `AppCard` memakai token; shadow hero ditulis ulang 4× secara manual |
| Tipografi | ❌ Sebagian besar inline | ±95 `TextStyle(` baru di luar tema (akademik 35, dashboard 23, payment 15, dst.); token `textTheme` hanya dipakai sebagian |
| Padding/spacing kartu | ⚠️ Sebagian | `AppSpacing` dipakai tidak konsisten; literal 20/22/24/28 dominan |
| Widget reusable | ✅ Cukup | `AppCard/IconTile/SectionTitle/SoftTag/StatusChip/PrimaryButton` menanggung banyak pengulangan; tetap ada `Container+BoxDecoration` manual per layar untuk hero |
| Ikon | ❌ Generik | semua Material `*_outlined`; tidak ada paket ikon 3D/asset ikon |

Implikasi refresh: penyeragaman tipografi/radius literal boleh dilakukan
**hanya bila** tidak mengubah ukuran layout yang terlihat; token baru
(ornamen, tint ilustrasi) sebaiknya ditambahkan ke `app_theme.dart` alih-alih
tersebar.

### 10.5 Perbedaan dokumen lama vs kode aktual (perlu diketahui ChatGPT)

`README.md:30-36` dan `DOKUMENTASI_UI_UX_WEBSITE.md` mendokumentasikan palet
**sebelum** redesign terakhir: latar `#EEF6DF`, lime `#B7E629`, gelap
`#09150D/#14271A`, radius kartu 20. **Kode aktual memakai** ivory `#F7F8F2`,
`limeAccent #DDF478`, gelap `#0C1710/#15211A`, radius kartu 24 — ikuti kode,
bukan README. README juga menyebut "3 test" (aktual 6) dan mengklaim file
bottom bar "tidak diubah dalam redesign" dengan SHA-256 tertentu; riwayat Git
menunjukkan `modern_bottom_bar.dart` **memang diubah** pada commit `c07fb8a`
(429 baris) — klaim SHA itu merujuk pada sub-tahap tertentu dan tidak berlaku
untuk keseluruhan riwayat (§12).

---

## 11. Inventaris asset

### 11.1 Yang terdaftar di `pubspec.yaml` (baris 60-80)

| Path | Jenis | Dipakai? | Di mana |
|---|---|---|---|
| `assets/images/logo-al-amien.webp` (960×960 WEBP RGB, 19 KB) | Logo | ✅ | Splash (`splash_screen.dart:23,226-231`, tampil 168×168) & Login (`login_screen.dart:210-213`, 104×104) — satu-satunya gambar yang benar-benar dirender aplikasi |
| `assets/fonts/PlusJakartaSans-400/500/600/700/800.ttf` (±29 KB each) | Font | ✅ | dideklarasikan **dua kali**: sebagai `assets` sekaligus keluarga `fonts` (`pubspec.yaml:62-66` dan `68-80`) — deklarasi ganda tidak berbahaya tetapi redundan |

### 11.2 Ada di disk tetapi TIDAK terdaftar / tidak dipakai kode

| Path | Ukuran/format | Status | Catatan |
|---|---|---|---|
| `assets/images/contohlogin.jpg` | 1080×1080 JPEG, 58 KB | tracked di Git | gambar referensi tampilan login; hanya disebut di komentar `login_screen.dart:6`. **Tidak** boleh dianggap aset UI |
| `assets/images/bottonbar.jpg` | 1200×2241 JPEG, 135 KB | **untracked** | screenshot referensi bottom bar; tidak direferensikan kode |
| `assets/images/Tangkapan Layar 2026-12-25 pukul 15.29.31.png` | 760×1638 PNG RGBA, 835 KB | **untracked** | screenshot referensi; nama ber-spasi — jangan dipakai sebagai nama asset |
| `assets/images/characters/` | folder **kosong** | — | tujuan ilustrasi 3D hasil refresh; sudah diantisipasi komentar `pubspec.yaml:82-83` |

### 11.3 Asset platform (template, bukan aset UI)

- Android: `ic_launcher.png` semua densitas (`mipmap-*`, template Flutter).
- iOS: `AppIcon.appiconset` 15 berkas template + `LaunchImage` 68 byte.
- Web: `favicon.png`, `icons/Icon-*.png` template.

Tidak ada asset yang dirujuk kode tetapi hilang dari disk. Sebaliknya, tidak
ada rujukan ke `characters/*` sama sekali (ilustrasi belum dibuat — sesuai
instruksi tahap ini).

---

## 12. Analisis perubahan Git (read-only)

Perintah yang dijalankan: `git status`, `git log --oneline/-stat`, `git diff --stat`,
`git branch -a`, `git ls-files`. **Tidak** ada mutasi Git yang dilakukan.

### 12.1 Kondisi sekarang

- Branch `main` @ `a02812a`, **sinkron dengan `origin/main`** (tidak ada commit lokal tertunda).
- `git diff HEAD` **kosong** — tidak ada perubahan tracked yang belum di-commit.
- Untracked (3, sama seperti §11.2): `bottonbar.jpg`, screenshot PNG, `package-lock.json` (artefak npm yang tidak relevan untuk project Flutter).

### 12.2 Tiga commit riwayat

| Commit | Isi | Relevan untuk refresh |
|---|---|---|
| `2c87e15` "feat: aplikasi WaliSantri … + perbaikan overflow & guard data kosong" | Fondasi awal: shell 5 tab, semua layar, data dummy, bottom bar v1, platform scaffolding (85 file) | Baseline struktur — **struktur inilah yang harus dipertahankan** |
| `c07fb8a` "feat: redesign UI WaliSantri — tema forest/emerald + Plus Jakarta Sans, splash Al-Amien, dashboard header tagihan, bottom bar bubble melengkung, Akademik responsif & animasi kehadiran/nilai" | **Redesign visual besar**: `app_theme.dart` ditulis ulang (386 baris berubah), font Plus Jakarta Sans + logo ditambahkan, splash baru, dashboard/akademik dirombak strukturnya sebagian, bottom bar diganti bubble beranimasi. **Tanpa dependency runtime baru** (hanya asset font/logo di pubspec) | Redesign ini **memang mengubah struktur layout & navigasi visual** (header dashboard baru, bottom bar baru, Akademik responsif) — itu masa lalu; batasan refresh berikutnya (§14) melarang pengulangan skala sebesar itu |
| `a02812a` "feat: halaman login nama wali + NIS santri, pembayaran akademik aktif, nilai terakhir coming soon" | Tambah `login_screen.dart`, perombakan Akademik (kehadiran per mapel + detail), pembayaran akademik aktif, kartu Coming Soon nilai; `contohlogin.jpg` masuk repo sebagai referensi | Alur fase splash→login→shell berasal dari sini |

### 12.3 Kesimpulan Git untuk tahap berikutnya

- "Redesign sebelumnya" = commit `c07fb8a` (+ penyempurnaan `a02812a`).
  Business logic yang disentuh tercatat hanya pada lingkup UI/state lokal
  (tab, animasi, form login dummy); tidak ada perubahan API/DB karena memang
  belum ada keduanya.
- Baseline refresh visual yang disetujui adalah **kondisi `a02812a` saat ini**,
  bukan kondisi sebelum `c07fb8a` dan bukan nilai-nilai di README lama.
- Sebelum implementasi refresh dimulai, putuskan nasib 3 file untracked
  (disarankan: **jangan commit** `package-lock.json` dan screenshot; pertimbangkan
  `.gitignore` — keputusan pemilik repo, di luar audit ini).

---

## 13. Permasalahan visual (temuan audit)

1. **Tidak ada wajah manusia/ilustrasi** — avatar di semua tempat adalah
   inisial teks atau ikon `person`; folder `characters/` kosong. Ini celah
   terbesar terhadap konsep "3D Clay".
2. **Ikon Material outline generik** di semua permukaan (menu cepat 26dp,
   kotak ikon 38/44dp, section title 34dp, bottom bar 24/28dp) — konsisten
   tetapi tanpa karakter premium/3D.
3. **Tipografi tersebar**: ±95 `TextStyle` inline di luar tema; inkonsistensi
   kecil (mis. label kartu 10.5sp ls1.1 vs chip 11sp ls1.6 vs "COMING SOON"
   11sp ls2.2) — aman secara visual, tetapi menyulitkan standarisasi.
4. **Radius & shadow literal duplikat**: hero gradien di 5 tempat menulis
   ulang shadow yang nyaris identik alih-alih `AppShadows.hero()`;
   radius 12/14/16/18/20/28 tersebar tanpa token.
5. **Kartu hero semuanya "kotak gradien + lingkaran samar"** — ornamen arch
   hanya ada di header dashboard/splash/login; kartu total (Bayar/History),
   header Akademik, dan header detail absensi masih polos gradien sehingga
   terasa lebih kosong daripada hero utama.
6. **`AppCard` bertint kehilangan shadow** (`common_widgets.dart:204`) —
   dua kartu statistik sengaja rata; bila refresh ingin memberi elevasi
   lembut pada kartu tint, harus dilakukan sadar di widget bersama, bukan per layar.
7. **Warna teks di atas gradien selalu putih/α manual** — konsisten, tetapi
   tidak ada token "teks di atas hero" untuk mode gelap/terang; nilai α
   berulang (0.78, 0.70, 0.14, 0.16, 0.20) tanpa standarisasi.
8. **Empty state masih ikon Material 48dp** (History, Detail Absensi) dan
   `IconTile` 44dp (Pembayaran Akademik kosong) — peluang ilustrasi, tetapi
   ruangnya kecil (§15).
9. **Potensi sempit di layar kecil**: ringkasan dashboard selalu 2 kolom
   dengan angka 28sp; label bottom bar "Pengaturan" 11sp di bar maks 560
   (aman di 360px menurut test, **belum terverifikasi** di 320px).
10. **Ikon aplikasi masih template Flutter** — di luar cakupan refresh layar,
    tetapi layak dicatat untuk identitas premium (§15 butir terakhir).

---

## 14. Batasan visual refresh (disetujui pemilik)

**Boleh diubah:** warna latar halaman, warna/gradien kartu, radius, shadow,
tipografi, ikon, dekorasi visual, ilustrasi karakter muslim 3D, ornamen
Islamic arch, siluet masjid opacity rendah, styling tombol, styling status
pembayaran, styling progress indicator, styling navigasi **tanpa mengubah
strukturnya**, dan penyesuaian padding internal **minimal** untuk ruang ilustrasi.

**Tidak boleh diubah:** struktur utama layout, posisi/urutan section, urutan
& jumlah kolom, struktur bottom navigation (dan bukan sidebar), fitur,
routing, business logic, autentikasi, API, model data, state management,
database, halaman baru, dan penggantian data aktual dengan dummy baru.
Prinsip: *pertahankan struktur dan fungsi, tingkatkan kualitas visualnya.*

---

## 15. Daftar kebutuhan asset 3D (untuk dibuat terpisah oleh pemilik)

Semua rekomendasi **PNG transparan** kecuali dinyatakan lain, gaya
"soft 3D clay — matte, tepi membulat, palet forest/emerald/sage/lime/ivory,
pencahayaan lembut tanpa bayangan dramatis". Resolusi ekspor mengikuti
ukuran tampil ×3 (untuk crisp di retina). Penempatan menempati **kotak
widget yang sudah ada** kecuali disebut "butuh penyesuaian widget".

| # | Nama file (usulan) | Folder | Deskripsi | Gaya | Resolusi ekspor | Rasio | Transparan? | Widget tujuan | Posisi | Ukuran tampil (dp) | Risiko |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | `santri-l-putra-bust-3d.png` | `assets/images/characters/` | Bust santri laki-laki tersenyum, memakai peci & kemeja/seragam pondok hijau, memegang kitab; potrait kepala-bahu | 3D clay lembut | 512×512 (±render 52×3=156; 512 memberi ruang crop) | 1:1 | Ya | Avatar `_KartuSantriRingkas` (lingkaran 52×52, `dashboard_screen.dart:515-531`) | Menggantikan Container lingkaran gradien+inisial, **kotak tetap 52×52** | 52×52 (crop lingkaran `ClipOval`) | Rendah — teks di samping tidak berubah; wajah kecil tetap terbaca bila fitur wajah simpel. **Bust saja**, jangan full-body di slot ini |
| 2 | `santri-l-putra-hero-3d.png` | `assets/images/characters/` | Full/¾ body santri laki-laki melambai, peci, tas kitab; pose ramah untuk hero | 3D clay | 1024×1024 | 1:1 (objek ~0.7 lebar frame) | Ya | Header Dashboard **hanya bila** ruang kosong arсh kanan dipakai — saat ini arсh ornamen menempati kanan atas; penempatan aman: sudut kanan-bawah hero di atas tombol? **Tidak aman**: header padat di tengah. Rekomendasi jujur: **tunda** sampai pemilik menyetujui penambahan `Positioned` baru di `Stack` hero (stack sudah ada, tambahan anak tidak mengubah layout) | Kanan atas di dalam arсh yang sudah ada | maks 120×160 | Sedang — menutupi ornamen & berpotensi tabrakan teks nominal tengah di layar sempit. Alternatif aman: pakai di **kartu promo Pengumuman** sebagai ganti lingkaran ornamen (lihat #8) |
| 3 | `wali-laki-3d.png` | `assets/images/characters/` | Wali laki-laki paruh baya bersongkok/kemeja sopan, dada ke atas | 3D clay | 512×512 | 1:1 | Ya | Avatar sapaan header Dashboard 46×46 (`:294-314`) **dan/atau** avatar Pengaturan 56×56 (`settings_screen.dart:81-94`) | Mengganti lingkaran inisial, kotak tetap | 46×46 / 56×56 | Rendah-sedang — dua slot berbeda memakai file sama dengan crop berbeda (`BoxFit.cover`); identitas "wali" generik, jangan menyerupai orang spesifik |
| 4 | `ikon-kalender-3d.png` | `assets/images/icons3d/` (baru) | Kalender mini clay dengan centang, daun hijau menonjol | 3D clay | 192×192 | 1:1 | Ya | Kotak ikon `_StatCard` kehadiran 38dp (`dashboard_screen.dart:790-801`) | Mengganti `Icon(calendar_month_outlined,19)`, kotak 38 tetap | 22×22 di dalam kotak 38 | Rendah |
| 5 | `ikon-piala-3d.png` | `assets/images/icons3d/` | Piala/trofi clay emas-hijau lembut atau grafik naik + bintang | 3D clay | 192×192 | 1:1 | Ya | Kotak ikon `_StatCard` nilai 38dp (`:790-801` jalur kedua) | Sama seperti #4 | 22×22 | Rendah |
| 6 | `ikon-dompet-3d.png` | `assets/images/icons3d/` | Dompet clay hijau dengan kartu/teks "Rp" timbul | 3D clay | 192×192 | 1:1 | Ya | (a) Tombol header "Pilih Cara Bayar" — ikon 17dp **terlalu kecil** untuk 3D, lebih baik tetap ikon vektor; (b) kotak ikon `_KartuPilihan` 44dp di Bayar (`payment_screen.dart:307-323`) | (b) di dalam kotak 44 yang ada | (b) 24×24 | Rendah untuk (b); **hindari (a)** |
| 7 | `ikon-bank-3d.png` · `ikon-bank-digital.png` | `assets/images/icons3d/` | Gedung bank mini clay / ponsel dengan logo abstrak (tanpa logo Bank Al-Amien tiruan) | 3D clay | 192×192 | 1:1 | Ya | Kotak ikon `_KartuPilihan` metode 44dp (`payment_screen.dart:307-323`) | Mengganti ikon `account_balance`/`money` outline di kotak yang sama | 24×24 | Rendah |
| 8 | `ikon-akademik-3d.png` | `assets/images/icons3d/` | Buku + topi wisuda/topi santri clay | 3D clay | 256×256 | 1:1 | Ya | Menu cepat Akademik 26dp (`dashboard_screen.dart:598-603`) &/atau kotak kategori Akademik 44dp di Bayar | Slot ikon yang ada; untuk menu cepat tampilkan ±28dp | 28×28 (menu) / 26×26 (kartu) | Rendah-sedang di menu cepat: tinggi kolom ikon bertambah ±2dp, kartu menu ikut meninggi ~2dp — masih dalam overlap hero |
| 9 | `ikon-dapur-3d.png` | `assets/images/icons3d/` | Mangkuk steaming clay + sendok, nada lime/sage | 3D clay | 192×192 | 1:1 | Ya | Kotak ikon kategori Dapur 44dp di Bayar (`payment_screen.dart:428-444`) | Di dalam kotak 44 | 24×24 | Rendah |
| 10 | `ikon-riwayat-3d.png` | `assets/images/icons3d/` | Jam/arsip clay dengan centang | 3D clay | 192×192 | 1:1 | Ya | Menu cepat History 26dp + kotak header History 48dp (`history_screen.dart:73-89`) | Slot yang ada | 28×28 / 26×26 | Rendah |
| 11 | `ikon-pengaturan-3d.png` | `assets/images/icons3d/` | Roda gigi clay hijau lembut | 3D clay | 192×192 | 1:1 | Ya | Menu cepat Pengaturan 26dp; **jangan** dipakai di bottom bar (lihat §15.1) | Slot menu cepat | 28×28 | Rendah |
| 12 | `ikon-bell-3d.png` | `assets/images/icons3d/` | Lonceng clay kecil | 3D clay | 192×192 | 1:1 | Ya | Tombol notifikasi AppBar (`main_shell.dart:78-92`, slot IconButton standar) | Mengganti ikon di dalam tombol yang sama | 22×22 | Sedang — tombol AppBar mungil; ikon 3D berdetail hilang. **Opsional**, ikon vektor boleh dipertahankan |
| 13 | `empty-riwayat-3d.png` | `assets/images/characters/` | Karakter santri duduk dengan folder kosong, pose sabar | 3D clay | 768×768 | 1:1 | Ya | Empty state History (ikon 48dp saat ini, `history_screen.dart:150-164`) | **Butuh penyesuaian widget**: ganti ikon 48 menjadi gambar ±120dp di kolom yang sama (tinggi empty-state bertambah, tidak mengubah struktur halaman) | 120×120 | Sedang — hanya tampil saat filter kosong; tidak mengganggu layout normal |
| 14 | `empty-absensi-3d.png` | `assets/images/characters/` | Karakter santri memegang papan kosong / kalender kosong | 3D clay | 768×768 | 1:1 | Ya | Empty state Detail Absensi (ikon 48dp, `akademik_screen.dart:1390-1410`) | Sama pola dengan #13 | 120×120 | Sedang — sama |
| 15 | `comingsoon-nilai-3d.png` | `assets/images/characters/` | Santri + buku rapor tertutup dengan pita "segera", pose menanti | 3D clay | 1024×768 | 4:3 | Ya | Kartu `_ComingSoonNilai` (`akademik_screen.dart:1572-1690`) — di kanan judul besar saat ini masih kosong (lingkaran ornamen) | `Positioned` baru di `Stack` kartu yang sudah ada (kanan atas), di atas lingkaran ornamen | maks 140×105 | Sedang — teks kiri harus tetap ≥60% lebar; di 320dp sembunyikan/crop aset (atau tampilkan hanya ≥600px via `LayoutBuilder` yang sudah ada di halaman) |
| 16 | `siluet-masjid-lembut.png` | `assets/images/ornaments/` | Siluet masjid kubah+2 menara, satu warna putih | Flat siluet lembut (bukan clay) | 1600×900 | 16:9 | Ya | Dipasang sebagai `Positioned` di `Stack` yang **sudah ada**: header Dashboard (`:254-255`), kartu promo Pengumuman (`:859`), kartu Coming Soon, hero Login, Splash, `_TotalDanInstruksi` Bayar | Kanan/bawah, ter-clip oleh `ClipRRect` induk (header & promo & CS sudah ter-clip; `_TotalDanInstruksi` belum — perlu `ClipRRect` pembungkus = penyesuaian widget kecil) | lebar tampil 180–260 (crop) | Rendah-sedang — wajib α ≤0.10–0.14 agar teks putih tetap terbaca; jangan menaruh siluet di belakang nominal 34sp |
| 17 | `ornamen-arch-garis.png` *(opsional)* | `assets/images/ornaments/` | Arch Islam tipis (garis ganda) putih | Garis flat | 800×1000 | 4:5 | Ya | Pengganti pola arch `Container` manual di header/splash/login | Slot ornamen yang sama | mengikuti kotak lama | Rendah — manfaat marginal; arch manual saat ini sudah rapi dan tidak butuh asset |

**Tidak direkomendasikan sebagai asset gambar:** ikon bottom bar (slot
24dp outline / 28dp filled dalam bubble 62dp — gambar 3D akan kehilangan
perubahan visual aktif/non-aktif dan keterbacaan label 11sp; pewarnaan ulang
Material icon yang ada jauh lebih aman), ikon tombol kecil 17dp,
dan karakter perempuan — model data tidak memiliki field gender (§2);
bila di masa depan API menyediakan gender, tambahkan
`santri-p-putri-bust-3d.png` mengikuti spesifikasi #1 dengan hijab krem/
sage dan peci→hijab, **tanpa** mengubah widget (slot yang sama).

### 15.1 Urutan pembuatan yang disarankan (oleh pemilik, via ChatGPT Image)

**Batch 1 (dampak terbesar, risiko terkecil):** #1 bust santri, #4 kalender,
#5 piala, #8 akademik, #9 dapur, #10 riwayat, #11 pengaturan, #6/#7 metode bayar.
**Batch 2 (ornamen):** #16 siluet masjid (uji α dulu di satu hero).
**Batch 3 (opsional/butuh penyesuaian kecil):** #3 wali, #13/#14 empty state,
#15 coming soon, #12 bell, #2 hero full-body (hanya dengan persetujuan eksplisit).

Prompt gaya yang konsisten untuk semua asset (siapkan pemilik):
`"soft 3D clay illustration, matte finish, rounded shapes, forest green
#064E3B and emerald #059669 palette with sage and soft lime accents, warm
ivory background removed / transparent background, soft studio lighting,
no text, no watermark, cute but premium, Indonesian pesantren student
character with peci"` — sesuaikan objek per asset.

---

## 16. Rekomendasi visual per komponen

Kolom "Dampak" membedakan: **Styling murni** (hanya nilai token/style di file
yang sama, tanpa tambah/hapus widget) vs **Penyesuaian widget** (tambah
`Positioned`/`Image` anak, atau ganti anak ikon → gambar di slot yang sama —
struktur luar tetap).

| Halaman | Komponen | Kondisi saat ini | Rekomendasi visual | Asset yang dibutuhkan | File terkait | Dampak |
|---|---|---|---|---|---|---|
| Semua | Latar halaman | `ivory #F7F8F2` datar (terang), `#0C1710` (gelap) via tema | Pertahankan ivory; opsional gradien vertikal sangat halus ivory→`#EEF3EE` hanya lewat `scaffoldBackgroundColor`/dekorasi dekoratif di tema — **jangan** per halaman | — | `app_theme.dart:178-180` | Styling murni (bila lewat tema) |
| Semua | Kartu putih (`AppCard`/`Card`) | putih, radius 24, border tipis, shadow kartu | Pertahankan; naikkan kehangatan: border `borderColor`, shadow token `AppShadows.card` konsisten (termasuk kartu tint hero manual) | — | `common_widgets.dart:175-216`, `app_theme.dart:205-214` | Styling murni |
| Dashboard | Header hero | gradien 3-stop + arch + lingkaran | Siluet masjid α0.10 di kanan bawah **di dalam Stack yang ada**; pertahankan semua angka/posisi teks | #16 | `dashboard_screen.dart:247-286` | Penyesuaian widget (tambah 1 anak `Positioned`) |
| Dashboard | Nominal tagihan 34sp + chip status | putih beranimasi; chip warningBg | Pertahankan ukuran & animasi; chip status boleh memakai `StatusChip` bersama agar seragam dengan History (saat ini chip hero ditulis manual `:374-405`) | — | `dashboard_screen.dart:374-405`, `common_widgets.dart:131-173` | Styling murni (bila chip disamakan ukurannya — **periksa tinggi chip**: `StatusChip` padding h10v5 vs hero h12v6; samakan lewat parameter, jangan mengubah layout luar) |
| Dashboard | Tombol "Pilih Cara Bayar" | lime di atas hero, minH 44, isi manual | Pertahankan lime; samakan radius pill dengan tombol lain secara sadar — **catatan:** tombol ini mengecilkan tinggi dari standar tema 52→44; jangan menaikkan ke 52 tanpa menyadari header bertambah tinggi ±8dp | — | `dashboard_screen.dart:427-447` | Styling murni bila hanya warna/radius |
| Dashboard | Menu cepat | ikon outline 26dp, label 12sp | Ganti ikon outline → gambar 3D #8/#10/#11 + ikon dompet (#6 varian menu) **di slot ikon yang sama**; label & InkWell tetap | #6,#8,#10,#11 | `dashboard_screen.dart:590-650` | Penyesuaian widget (anak ikon saja) |
| Dashboard | Kartu Santri Ringkas | avatar lingkaran gradien + inisial | Ganti isi lingkaran → bust 3D #1 dengan crop lingkaran yang sama; teks "KARTU SANTRI DIGITAL" tetap | #1 | `dashboard_screen.dart:503-586` | Penyesuaian widget (isi avatar saja) |
| Dashboard | `_StatCard` Kehadiran / Nilai | tint sage/lime, kotak ikon putih 38, angka 28sp, bar 6dp | Ganti ikon → #4/#5 di kotak yang sama; bar boleh memakai `ProgressIndicatorTheme` tema (sudah pill/minH6) agar konsisten; pertahankan tint & angka | #4,#5 | `dashboard_screen.dart:760-842` | Penyesuaian widget (ikon) + styling murni (bar) |
| Dashboard | Kartu promo Pengumuman | gradien padat + 2 lingkaran | Siluet masjid #16 menimpa lingkaran; opsional karakter #2 kecil di kartu ini (bukan header) bila ruang kanan kosong terkonfirmasi | #16,(#2) | `dashboard_screen.dart:846-936` | Penyesuaian widget |
| Akademik | Header hero profil | gradien radius 28, avatar inisial border lime, ikon school lime kanan | Isi avatar → bust #1 (crop lingkaran); ikon school kanan → #8 (ukuran tampil 34 saat ini) di slot yang sama; tambah siluet #16 opsional | #1,#8,#16 | `akademik_screen.dart:265-393` | Penyesuaian widget (isi slot) |
| Akademik | Baris jadwal & kehadiran per mapel | timeline mobile / kartu grid; bar warna ambang (≥90 emerald, ≥75 warningText, else dangerText) | Pewarnaan bar & titik timeline boleh diselaraskan token; **jangan** mengubah ambang warna atau susunan | — | `akademik_screen.dart:454-695,1065-1161` | Styling murni |
| Akademik | Kartu Coming Soon Nilai | gradien + ornamen lingkaran/arch, kosong di kanan | Pasang #15 di kanan atas Stack yang ada; siluet #16 opsional | #15,#16 | `akademik_screen.dart:1543-1694` | Penyesuaian widget |
| Akademik | Detail Absensi | header gradien, chip filter, baris status | Samakan shadow hero manual → token; chip status sudah `SoftTag`; empty state → #14 | #14 | `akademik_screen.dart:1220-1537` | Styling murni + penyesuaian (empty state) |
| Bayar | Kartu kategori Akademik/Dapur | kotak ikon 44 outline/gradien saat terpilih, badge centang | Ikon → #8/#9 (24dp di kotak 44); keadaan terpilih tetap border emerald + tint `primaryLight` | #8,#9 | `payment_screen.dart:384-465` | Penyesuaian widget (ikon) |
| Bayar | Kartu metode | sama pola 44dp | Ikon → #7 (bank) dan #6 (dompet/cash) di kotak yang sama | #6,#7 | `payment_screen.dart:266-351` | Penyesuaian widget (ikon) |
| Bayar | Kartu total gradien | gradien polos radius 28 + instruksi | Siluet #16 (perlu `ClipRRect` pembungkus — satu-satunya hero yang belum ter-clip); tombol "Sudah bayar? Lihat History" tetap teks lime | #16 | `payment_screen.dart:467-574` | Penyesuaian widget (clip + Positioned) |
| History | Hero total + baris riwayat | gradien polos; kotak ikon status 44 | Siluet #16 di hero; kota ikon status tetap vektor (check/schedule terbaca); empty state → #13 | #16,#13 | `history_screen.dart:57-111,150-256` | Penyesuaian widget |
| Pengaturan | Avatar profil & menu tile | ikon `person`/outline dalam `IconTile` | Avatar → #3 (56dp crop lingkaran); `IconTile` menu tetap vektor (konsisten & terbaca) | #3 | `settings_screen.dart:75-115,212-242` | Penyesuaian widget (avatar saja) |
| Login | Hero + logo | gradien + arch manual, logo 104 menimpa | Siluet #16 di hero; logo tetap; karakter #1 **jangan** ditambah (hero sudah berisi logo menonjol) | #16 | `login_screen.dart:126-219` | Penyesuaian widget (ornamen) |
| Splash | Latar gradien | arch manual + logo | Siluet #16 αrendah opsional; sisanya (animasi, ukuran logo) jangan disentuh | #16 | `splash_screen.dart:135-181` | Penyesuaian widget (ornamen) |
| Shell | AppBar + tombol notifikasi | transparan, kotak 16 | Pertahankan; ikon bell → #12 **opsional** | (#12) | `main_shell.dart:61-95` | Penyesuaian widget (ikon) |
| Shell | Bottom bar | bubble 62 animasi hop | **Warna saja** boleh disesuaikan (bubble tetap permukaan `surface`, ikon aktif forest/emerald); ikon gambar 3D **tidak direkomendasikan** (§15) | — | `modern_bottom_bar.dart` (baca token `AppColors` saja) | Styling murni |
| Global | Ikon launcher | template Flutter | Di luar cakupan refresh layar; bila diminta: buat versi clay dari logo yang sama untuk semua densitas | logo turunan | `android/…/mipmap-*`, `ios/…/AppIcon.appiconset` | Styling murni (asset platform) — **persetujuan terpisah** |

---

## 17. Risiko dan batasan implementasi

1. **Deklarasi asset:** setiap PNG baru wajib ditambahkan ke `pubspec.yaml`
   (folder `assets/images/characters/`, `assets/images/icons3d/`,
   `assets/images/ornaments/`) — folder baru tidak otomatis ter-bundle.
   Jangan deklarasikan file yang belum ada (runtime error).
2. **Ukuran bundle:** ekspor 512–1024px PNG transparan untuk 17 asset dapat
   berukuran total ±2–6 MB; pertimbangkan kompresi/WebP hanya untuk aset
   yang tidak butuh transparansi rumit (logo saat ini satu-satunya WebP).
3. **Keterbacaan di slot kecil (≤52dp):** detail wajah 3D mudah hilang;
   uji di 46/52dp sebenarnya, bukan hanya di pratinjau besar.
4. **Mode gelap:** semua usulan gambar harus diuji di atas `cardDark #15211A`
   dan tint α0.16 (mode gelap `AppCard`/`IconTile` meng-α-kan warna);
   ilustrasi terang dapat tampak "menempel" — uji kedua mode.
5. **Animasi count-up:** teks nominal/ringkasan berubah lebar saat animasi
   berjalan; gambar tidak boleh berada di baris yang sama dengan teks
   beranimasi tersebut.
6. **Widget test mengikat teks & struktur tertentu** (mis. "KARTU SANTRI
   DIGITAL", "Pilih Cara Bayar", hitungan kehadiran, label bottom bar).
   Refresh tidak boleh mengubah string/struktur yang diuji, atau test harus
   disesuaikan **dengan persetujuan** di tahap implementasi.
7. **Overflow di 320dp belum terverifikasi** — dashboard 2 kolom dan label
   "Pengaturan" adalah titik paling sempit; verifikasi visual (screenshot)
   memang tercatat sebagai pekerjaan tertunda di `README.md:101`.
8. **Padding overlap hero (−28/54)** tidak boleh diubah saat menempatkan
   ilustrasi hero; menambah `Positioned` di `Stack` yang ada adalah jalan aman.
9. **Gender karakter:** tanpa field gender di model, pilihan karakter
   laki-laki/perempuan per santri tidak mungkin otomatis; jangan hardcode
   asumsi gender ke dalam widget.
10. **Nama file:** hindari spasi dan karakter non-ASCII (pelajaran dari
    `Tangkapan Layar … .png` yang untracked), pakai kebab-case ASCII.
11. **Aksesibilitas:** gambar ilustrasi sebaiknya diberi `semanticLabel`
    atau dibungkus `ExcludeSemantics` bila murni dekoratif, agar pembaca
    layar tidak membacakan nama file.

---

## 18. Daftar file kandidat yang nantinya perlu dimodifikasi

Diurutkan dari dampak tertinggi untuk tahap implementasi (bukan untuk diubah sekarang):

| Prioritas | File | Perubahan visual yang dibayangkan | Jenis |
|---|---|---|---|
| 1 | `lib/app/app_theme.dart` | Token tambahan bila perlu (mis. α ornamen), penyeragaman shadow hero; **palet inti dipertahankan** | Styling murni |
| 1 | `lib/screens/dashboard_screen.dart` | Avatar kartu santri (#1), ikon menu cepat (#6/#8/#10/#11), ikon stat card (#4/#5), siluet hero/promo (#16) | Penyesuaian widget terbatas (isi slot) |
| 1 | `pubspec.yaml` | Deklarasikan folder asset baru **setelah** file PNG tersedia | Konfigurasi asset |
| 2 | `lib/widgets/common_widgets.dart` | Opsional: dukungan gambar pada `IconTile` (slot ikon) agar semua layar berbagi jalur yang sama | Penyesuaian widget bersama |
| 2 | `lib/screens/payment_screen.dart` | Ikon kategori & metode (#6/#7/#8/#9), clip+siluet kartu total (#16) | Penyesuaian widget (ikon) |
| 2 | `lib/screens/akademik_screen.dart` | Avatar & ikon header (#1/#8), ilustrasi Coming Soon (#15), empty state (#14) | Penyesuaian widget terbatas |
| 3 | `lib/screens/history_screen.dart` | Siluet hero (#16), empty state (#13) | Penyesuaian widget |
| 3 | `lib/screens/login_screen.dart`, `splash_screen.dart` | Siluet (#16) pada hero yang sudah ada | Penyesuaian ornamen |
| 3 | `lib/screens/settings_screen.dart` | Avatar wali (#3) | Penyesuaian widget (isi avatar) |
| 4 | `lib/screens/main_shell.dart` | Ikon bell (#12) — opsional | Penyesuaian widget (ikon) |
| 4 | `lib/widgets/modern_bottom_bar.dart` | **Bila diizinkan:** pewarnaan token saja | Styling murni |
| — | `lib/data/dummy_data.dart`, `lib/main.dart`, routing, model | **Tidak disentuh** dalam refresh visual | — |

---

## 19. Kesimpulan

WaliSantri berada pada posisi yang baik untuk visual refresh terbatas:
design token terpusat (`AppColors` forest/emerald/sage/lime/ivory, dua
gradien, radius/shadow token), widget reusable sudah ada, dan struktur
dashboard (hero → menu cepat menimpa → kartu santri → ringkasan bento →
pengumuman) memiliki slot-slot jelas yang dapat diisi ilustrasi 3D
**tanpa mengubah layout**: avatar 52dp kartu santri, kotak-kotak ikon
38/44dp, ikon menu cepat 26dp, dan `Stack` ornamen yang sudah ada di
hero/promo/coming-soon. Syaratnya disiplin pada batasan §14: tidak
memindahkan section, tidak mengubah kolom/urutan, tidak menyentuh
routing/data/logic, dan menguji setiap asset di ukuran slot aslinya
dalam mode terang dan gelap. Urutan kerja yang disarankan: buat
Batch 1 asset (§15.1) → deklarasikan di `pubspec.yaml` → terapkan per
slot mulai dari Dashboard (§16) → verifikasi `flutter analyze`,
`flutter test`, dan screenshot 320/360/600/760px terang+gelap sebelum
melanjutkan ke batch berikutnya.

*Tahap audit selesai. Menunggu arahan pemilik untuk tahap implementasi.*
</s>
