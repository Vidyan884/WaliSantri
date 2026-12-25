# Dokumentasi Evaluasi UI/UX — WaliSantri

> Dokumen audit tampilan dan pengalaman pengguna berdasarkan **kondisi project
> yang sebenarnya saat dokumen ini dibuat**. Dokumen ini tidak mengubah kode
> dan bukan desain ulang — tujuannya menjadi dasar audit/redesign tahap berikutnya.

## Cara membaca dokumen ini (label bukti)

Setiap temuan diberi label agar tidak mencampur fakta dengan dugaan:

| Label | Arti |
|---|---|
| **[Kode]** | Terbukti langsung dari kode sumber yang dibaca (referensi `file:baris`). |
| **[Test]** | Tercakup di `test/widget_test.dart` (isi test diperiksa; dokumen ini tidak menjalankan ulang build/test). |
| **[Visual]** | **Belum terbukti** — perlu pengujian visual langsung (screenshot/device/browser) karena **tidak ada file screenshot di dalam project** (pemeriksaan folder: hanya ikon platform Android/iOS/Web). |

---

## 1. Informasi Project

### 1.1 Identitas & platform **[Kode]**

- Nama aplikasi di dalam kode: **WaliSantri** (`lib/main.dart:23`, `MaterialApp.title`).
- Nama package Dart: `wali_santri`, versi `1.0.0+1` (`pubspec.yaml:1,19`).
- Deskripsi package: *"aplikasi orang tua/wali santri (dashboard, data akademik, pembayaran Bank Al-Amien/Cash, riwayat, pengaturan)"* (`pubspec.yaml:2`).
- Walaupun dokumen ini diminta untuk "website", project ini sebenarnya **aplikasi Flutter multiplatform**: folder platform yang ada hanya `android/`, `ios/`, dan `web/` (tidak ada folder `windows/`, `macos/`, `linux/`). Platform web ditambahkan khusus untuk preview di browser; `flutter run -d chrome` adalah cara menjalankannya di desktop.

### 1.2 Framework & versi **[Kode]**

- **Flutter** dengan Material Design 3 (`useMaterial3: true`, `lib/app/app_theme.dart:37`).
- SDK Dart `^3.9.2` (`pubspec.yaml:22`). SDK Flutter di mesin pengembangan: terpasang di `C:\flutter` (hasil `flutter doctor` pada sesi sebelumnya: Flutter 3.35.5 stabil).
- Bahasa UI: **Bahasa Indonesia** dengan beberapa istilah Inggris yang dipertahankan (`Dashboard`, `History`, `Cash (Tunai)`, `Switch`-label berbahasa Indonesia).

### 1.3 Struktur frontend **[Kode]**

Total 11 file Dart di `lib/` (±2.500 baris):

```
lib/
├── main.dart                     (34 baris)   entry point + state tema gelap
├── app/
│   └── app_theme.dart            (116 baris)  palet AppColors + ThemeData
├── data/
│   └── dummy_data.dart           (210 baris)  model + data contoh statis
├── screens/
│   ├── main_shell.dart           (85 baris)   AppBar + IndexedStack + bottom bar
│   ├── dashboard_screen.dart     (357 baris)  halaman Dashboard
│   ├── akademik_screen.dart      (718 baris)  halaman Data Akademik
│   ├── payment_screen.dart       (299 baris)  halaman Bayar (Bank Al-Amien/Cash)
│   ├── history_screen.dart       (171 baris)  halaman History
│   └── settings_screen.dart      (225 baris)  halaman Pengaturan
└── widgets/
    ├── common_widgets.dart       (57 baris)   SectionTitle, StatusChip
    └── modern_bottom_bar.dart    (272 baris)  bottom navigation kustom
```

- Semua halaman adalah widget Flutter biasa (mayoritas `StatelessWidget`); hanya `MainShell`, `HistoryScreen`, `PaymentScreen`, `SettingsScreen`, dan `ModernBottomBar` yang stateful — masing-masing untuk state lokalnya sendiri (tab aktif, filter, pilihan tagihan/metode, switch, efek tekan).
- **Tidak ada aset gambar/font** di `pubspec.yaml` (tidak ada section `assets:`/`fonts:`) dan tidak ada widget `Image` sama sekali di `lib/` **[Kode]** — avatar memakai inisial teks, bukan foto.

### 1.4 Library UI & styling **[Kode]**

- Styling sepenuhnya lewat **tema Material 3 kustom** di `lib/app/app_theme.dart` — tidak ada CSS untuk tampilan aplikasi (file `web/index.html`/`manifest.json` adalah bawaan template Flutter Web; lihat temuan §7.1).
- Dependensi runtime di `pubspec.yaml:30-36` hanya:
  - `flutter` (SDK bawaan), dan
  - `cupertino_icons ^1.0.8` — tercantum, tetapi **tidak ditemukan pemakaiannya** di `lib/` (pencarian `Cupertino` = 0 hasil). Dependensi ini bawaan template dan saat ini tidak terpakai.
- Dependensi pengembangan: `flutter_test` + `flutter_lints ^5.0.0` (`pubspec.yaml:38-47`, konfigurasi di `analysis_options.yaml`).
- Package `qr_flutter` yang sempat dipakai **sudah dicabut** (`flutter pub remove`) mengikuti keputusan produk: pembayaran tidak memakai QR code sama sekali.

### 1.5 Sistem routing **[Kode]**

- **Tidak ada router eksternal** (tidak ada go_router/auto_route/dll) dan **tidak ada named routes**. `MaterialApp` hanya memakai `home:` (`lib/main.dart:22-31`).
- Navigasi = **state indeks tab** pada `MainShell`: `_index` (0–4) + `IndexedStack` (`lib/screens/main_shell.dart:25,35,66-78`). Bottom bar dan pintasan di Dashboard memanggil callback yang sama (`_goToTab`).
- Konsekuensi yang terbukti dari kode:
  - State tiap tab **dipertahankan** selama aplikasi hidup (pilihan di Bayar, filter di History, posisi scroll `ListView` tidak reset saat pindah tab) karena `IndexedStack` menjaga subtree tetap hidup.
  - Tidak ada URL/deep-link/antarmuka back-stack antarhalaman; satu-satunya `Navigator` yang dipakai adalah menutup dialog di Pengaturan (`lib/screens/settings_screen.dart:34,53,57`).
  - Perilaku tombol Back sistem terhadap kondisi ini **[Visual]** — perlu diuji di device (diduga keluar aplikasi, karena tidak ada halaman route di atas `home`).

### 1.6 Daftar halaman yang tersedia **[Kode]**

| # | Tab (bottom bar) | Judul AppBar | File | Fungsi |
|---|---|---|---|---|
| 1 | Dashboard | Dashboard | `lib/screens/dashboard_screen.dart` | Ringkasan: kartu santri, tagihan terdekat, statistik, pintasan, pengumuman |
| 2 | Akademik | Data Akademik | `lib/screens/akademik_screen.dart` | Jadwal hari ini, kehadiran, nilai |
| 3 | Bayar | Pembayaran | `lib/screens/payment_screen.dart` | Pilih tagihan belum dibayar + metode Bank Al-Amien/Cash |
| 4 | History | History | `lib/screens/history_screen.dart` | Total terbayar + riwayat dengan filter |
| 5 | Pengaturan | Pengaturan | `lib/screens/settings_screen.dart` | Profil wali, switch notifikasi & mode gelap, menu contoh, keluar |

Judul AppBar per tab terdaftar di `lib/screens/main_shell.dart:27-33`.

---

## 2. Inventarisasi Halaman

### 2.1 Kerangka bersama (shell) — semua halaman **[Kode]**

Setiap halaman tampil di dalam kerangka yang sama (`lib/screens/main_shell.dart`):

- `AppBar` putih (terang) / gelap (mode gelap) dengan judul sesuai tab aktif, satu ikon notifikasi berbadge **"2"**, dan garis divider 1px di bawahnya (`main_shell.dart:40-64`). Tombol notifikasi hanya menampilkan SnackBar *"Belum ada notifikasi baru (data contoh)"* — badge "2" dan isi pesan ini tidak saling mendukung (lihat §7).
- `IndexedStack` berisi kelima layar (`main_shell.dart:66-78`).
- `ModernBottomBar` melayang di bawah (`main_shell.dart:79-82`; detail di §5.1).

### 2.2 Dashboard **[Kode]**

File: `lib/screens/dashboard_screen.dart` (357 baris). Komponen utama (atas → bawah):

1. Sapaan `"Assalamu'alaikum, H. Abdul Rahman"` + subjudul statis (`:20-30`).
2. **Kartu santri digital** gradasi teal: avatar inisial, nama, NIS, kelas (`:46-111`).
3. **Kartu tagihan terdekat** (SPP Desember 2026, Rp450.000) dengan tombol utama **"Pilih Cara Bayar"** yang berpindah ke tab Bayar (`:113-184`).
4. **Dua kartu statistik** berdampingan: kehadiran 92% dan rata-rata nilai 86,6 (`:186-256`).
5. **Menu cepat** 4 lingkaran ikon (Akademik, Bayar, History, Pengaturan) yang berpindah tab (`:258-306`) — duplikasi jalur ke tab yang sama dengan bottom bar.
6. **Pengumuman** 2 itemListTile dalam satu Card (`:308-357`): pembayaran SPP dan pertemuan wali santri (tanggal tetap, teks statis).

Kondisi: seluruh isi **data contoh statis** dari `lib/data/dummy_data.dart`; angka statistik ditulis tangan di widget (`:197,206`), bukan dihitung dari model data yang sama dengan halaman lain (lihat §7).

### 2.3 Data Akademik **[Kode]**

File: `lib/screens/akademik_screen.dart` (718 baris — file terbesar). Urutan bagian: header → jadwal → kehadiran → nilai.

1. **Header santri** gradasi teal: avatar inisial, nama, NIS, chip kelas/tahun ajaran/asrama, panel wali kelas + tahun ajaran (`:68-168`).
2. **Jadwal hari ini** bergaya timeline: kolom jam (52px), rel titik+garis, kartu mapel berisi nama, chip ruang, dan guru (`:228-407`). Chip judul bertuliskan **"Hari ini"** yang statis (`:251-272`).
3. **Kehadiran bulan ini**: ring `CircularProgressIndicator` 104px dengan persen di tengah, legenda Hadir/Izin/Sakit, dan batang tersegmentasi (`:409-538`). Angka 22/1/1 adalah **konstanta di dalam widget** (`:412-415`), bukan dari model data.
4. **Nilai terakhir**: baris per mapel dengan lingkaran inisial berwarna menurut skor, bar nilai, skor besar, dan predikat A–D; chip "Rata-rata 86,6" dihitung dari data (`:571-718`).

Kondisi: jadwal/nilai dari `dummy_data.dart`; kehadiran hardcoded di widget. Tidak ada pemilihan hari/tanggal — "hari ini" selalu jadwal yang sama.

### 2.4 Bayar (Pembayaran) **[Kode]**

File: `lib/screens/payment_screen.dart` (299 baris).

1. Teks penjelasan alur (`:50-54`).
2. **"Tagihan belum dibayar"**: 3 `CheckboxListTile` dalam satu Card (SPP, Kitab & LKS, Asrama); SPP tercentang secara default (`:28,56-80`).
3. **"Cara pembayaran"**: dua kartu pilihan Bank Al-Amien / Cash (Tunai) bergaya radio kustom (border teal + ikon radio saat terpilih) (`:82-97,109-185`). Default: Bank Al-Amien.
4. **Kartu total + instruksi**: total format Rupiah, label metode, lalu panel biru muda berisi 3 langkah sesuai metode; bila tidak ada tagihan terpilih tampil pesan "Pilih minimal satu tagihan…" (`:187-299`). Tombol teks "Sudah bayar? Lihat History" berpindah ke tab History.

Kondisi penting **[Kode]**: **tidak ada tombol konfirmasi/penyelesaian pembayaran** dan tidak ada pencatatan apa pun — memilih metode hanya mengganti teks instruksi. Teks instruksi Bank Al-Amien secara eksplisit menyatakan nomor rekening resmi *"menyusul dari pondok"* (`:257-258`). Alur pembayaran QRIS/QR code memang tidak ada (sesuai keputusan produk terakhir).

### 2.5 History **[Kode]**

File: `lib/screens/history_screen.dart` (171 baris).

1. Kartu ringkasan "Total sudah dibayar" (dihitung dari data; Rp1.700.000 untuk data contoh) (`:40-78`).
2. Filter chip horizontal **Semua / Lunas / Menunggu** (`ChoiceChip`, berfungsi) (`:80-108`).
3. Daftar `ListTile` dalam satu Card: ikon status, label, tanggal+metode, nominal, dan `StatusChip` Lunas/Menunggu (`:122-167`). Ada **keadaan kosong** "Belum ada riwayat pada filter ini" (`:110-120`).
4. Item baris (`ListTile`) tidak bisa diketuk — tidak ada detail transaksi.

Catatan kode **[Kode]**: teks nominal + chip status diletakkan sebagai `trailing: Column` (`:150-161`) dalam `ListTile` — ini pola yang perlu diawasi di layar sempit **[Visual]** (risiko judul terpotong/overflow).

### 2.6 Pengaturan **[Kode]**

File: `lib/screens/settings_screen.dart` (225 baris).

1. Kartu profil wali (avatar ikon orang, nama, hubungan) (`:74-105`).
2. Dua `SwitchListTile`: **Notifikasi pembayaran** (state lokal saja, `:111-123`) dan **Mode gelap** (tersambung ke state root `main.dart`, berfungsi penuh di sesi ini) (`:125-137`).
3. Empat menu (Profil wali santri, Bahasa = "Indonesia", Bantuan & dukungan, Tentang WaliSantri = "v1.0.0") — semuanya membuka dialog *"Halaman ini belum terhubung ke backend…"* (`:23-40,146-173`).
4. Tombol **Keluar** (OutlinedButton merah) → dialog konfirmasi → SnackBar *"Anda sudah keluar (contoh)"*; teks dialog terus terang menyatakan login belum terhubung backend (`:42-67,175-189`).

Kondisi: halaman paling pendek isinya dibanding halaman lain; 4 dari ±7 kontrol adalah placeholder yang jujur diberi tahu sebagai contoh.

---

## 3. Evaluasi UI

### 3.1 Konsistensi warna **[Kode]**

- Palet terpusat dalam satu kelas `AppColors` (`lib/app/app_theme.dart:7-25`) dan **konsisten dipakai** di seluruh layar: teal utama `#0D9488`, gelap `#0F766E`, teks `#1F2937`, muted `#6B7280`, latar `#F3F4F6`, serta pasangan warna status sukses/info/peringatan/bahaya dari acuan aplikasi SAS.
- Token tema Material (`ColorScheme`, `cardTheme`, `chipTheme`, `switchTheme`, `filledButtonTheme`) didefinisikan di satu tempat (`app_theme.dart:27-116`) sehingga Card/Chip/Switch/tombol utama konsisten antarhalaman.
- Warna permukaan mengikuti mode: terang = putih di atas latar abu muda; gelap = permukaan `#1F2937` di atas `#111827` (`app_theme.dart:29-42,54-56`).
- **Inkonsistensi yang terbukti dari kode:**
  - Teks sekunder di banyak tempat memakai `AppColors.textMuted` (abu terang `#6B7280`) **tanpa penyesuaian mode gelap** — misalnya Dashboard (`dashboard_screen.dart:29,155,246,249`), Bayar (`payment_screen.dart:53,170,209,224`), History (`history_screen.dart:64`), Pengaturan (`settings_screen.dart:97,217`). Sebaliknya, Akademik dan bottom bar secara eksplisit beralih ke `Colors.white54/white60` di mode gelap (`akademik_screen.dart:305,383,420,692-695`; `modern_bottom_bar.dart:176-179,217`). Perlakuan dua gaya ini tidak seragam; keterbacaan teks muted di mode gelap **[Visual]** perlu diukur (kontras) sebelum dinyatakan lulus/gagal.
  - Metadata web masih memakai warna biru bawaan template `#0175C2` (`web/manifest.json:6-7`), tidak sejalan dengan palet teal aplikasi (lihat §7.1).
  - Blok gradasi teal dipakai berulang dengan pola sama (Dashboard `:55-59`, Akademik `:77-81`, tombol Bayar `modern_bottom_bar.dart:140-147`) — konsisten secara visual menurut kode, tetapi implementasinya disalin per-layar (lihat §6).

### 3.2 Typography **[Kode]**

- **Tidak ada `fontFamily` yang ditetapkan** di tema (`app_theme.dart` tidak memuatnya) → aplikasi memakai font bawaan platform (Roboto di Android, SF di iOS, default browser di Web). Tidak ada font kustom di `pubspec.yaml`.
- Skala teks campuran: sebagian memakai `textTheme` (`titleLarge`, `titleMedium`, `headlineSmall/Medium` — Dashboard, Pengaturan, total Bayar), sebagian besar memakai `TextStyle` inline dengan ukuran tersebar **10–22px** dan bobot 500–800. Contoh ukuran kecil yang berulang: label bottom bar 11px (`modern_bottom_bar.dart:243-254`), chip 11–12px (Dashboard `:83`, Akademik `:187,370`, `common_widgets.dart:50`), keterangan waktu 11–12px (Akademik `:303-308,688-698`).
- Judul AppBar seragam 20px/w700 (`app_theme.dart:48-52`); hierarki judul bagian tidak sepenuhnya seragam (ada `SectionTitle` bersama di `common_widgets.dart:6-31`, ada `_SectionHeader` khusus Akademik di `akademik_screen.dart:27-66`, dan judul "Pengumuman" manual di Dashboard `dashboard_screen.dart:329-334`).

### 3.3 Spacing & alignment **[Kode]**

- Pola halaman seragam: semua `ListView` memakai padding `16` kiri/kanan, `8` atas, `24` bawah (kelima layar, mis. `dashboard_screen.dart:18`, `payment_screen.dart:48`).
- Ritme vertikal antar-bagian umumnya 16px (Dashboard, Bayar, History, Pengaturan) dan 24px (Akademik `:16,18,20`). Padding dalam kartu umumnya 16px, kartu ringkasan/total 20px.
- Radius sudut: kartu tema 16px; kartu header/gradasi 20px; kartu instruksi 12px; chip 20px; bottom bar 28px; tombol utama 12px (tema). Variasi ini mengikuti hierarki komponen, bukan token terpusat — tidak ada konstanta radius/spacing bersama di luar nilai inline.
- Alignment konten rata kiri dengan ikon panduan di kiri pada daftar; rata tengah hanya pada total pembayaran dan teks keadaan kosong.

### 3.4 Layout **[Kode]**

- Semua halaman berupa **satu kolom `ListView`** berisi kartu-kartu; tidak ada grid responsif (kecuali dua kartu statistik Dashboard yang selalu berdampingan 50/50, `dashboard_screen.dart:191-211`) dan **tidak ada pembatas lebar konten** untuk tablet/desktop pada body halaman (satu-satunya `ConstrainedBox(maxWidth: 560)` ada di bottom bar, `modern_bottom_bar.dart:57-58`). Akibatnya menurut kode, di layar lebar kartu-kartu akan membentang selebar viewport — **[Visual]** perlu dipastikan dampaknya terhadap keterbacaan.
- Akademik memakai komposisi khusus: timeline jadwal (`IntrinsicHeight` + rel), ring kehadiran 104px + legenda, dan baris nilai.
- Tidak ada `RefreshIndicator`, tidak ada pemuatan bertahap/paginasi (data lokal statis).

### 3.5 Penggunaan ikon **[Kode]**

- Seluruh ikon adalah **Material Icons** bawaan Flutter (`uses-material-design: true`, `pubspec.yaml:58`); tidak ada ikon SVG/gambar/foto.
- Bottom bar konsisten: outline saat tidak aktif, filled saat aktif (`modern_bottom_bar.dart:30-40,232-244`).
- Inkonsistensi kecil yang terbukti: menu cepat Dashboard memakai `Icons.history` (**terisi**) untuk History sementara tiga menu lain outline (`dashboard_screen.dart:265-270`); ikon "Bayar" di menu cepat adalah `payments_outlined` (`:267`) sedangkan tombol tengah memakai `account_balance_wallet_outlined` (`modern_bottom_bar.dart:34-36`) — dua ikon berbeda untuk tujuan yang sama.
- Ikon status berwarna mengikuti palet (centang hijau untuk lunas, jam amber untuk menunggu, `history_screen.dart:128-144`).

### 3.6 Card, tabel, form, tombol, dan komponen lain **[Kode]**

- **Card**: komponen utama di semua halaman — `Card` tema (radius 16, tanpa elevation, border `outlineVariant`) dengan `margin: EdgeInsets.zero` karena jarak diatur `ListView`. Beberapa permukaan dibuat manual dengan `Container` (header gradasi, kartu timeline Akademik, panel instruksi Bayar, container bottom bar) yang meniru gaya kartu.
- **Tabel**: tidak ada. Data tabular ditampilkan sebagai daftar baris ListTile/kartu (History, Jadwal, Nilai).
- **Form**: tidak ada `TextField`/`TextFormField`/`DropdownButton` sama sekali (pencarian kode = 0). Interaksi isian yang ada: `CheckboxListTile` (Bayar), kartu pilihan radio kustom (Bayar), `SwitchListTile` (Pengaturan), dan `ChoiceChip` filter (History). Tidak ada validasi/pesan error karena tidak ada input teks.
- **Tombol**:
  - Tombol utama (`FilledButton`, tema teal radius 12): "Pilih Cara Bayar" di Dashboard (`dashboard_screen.dart:173-178`) dan "Keluar" di dialog konfirmasi.
  - `OutlinedButton` khusus: tombol Keluar di Pengaturan (`settings_screen.dart:175-189`).
  - `TextButton`: "Sudah bayar? Lihat History" (Bayar, `payment_screen.dart:236-239`) dan aksi dialog.
  - Halaman Bayar **tidak memiliki tombol aksi utama** — kartu metode berfungsi sebagai pilihan, dan alur berakhir di teks instruksi (lihat §2.4).
- **Dialog & SnackBar**: `AlertDialog` hanya di Pengaturan (info menu placeholder + konfirmasi keluar, `settings_screen.dart:23-67`); `SnackBar` untuk notifikasi AppBar dan keluar contoh. Tidak ada bottom sheet, snackbar lain, atau dialog loading.
- **Progress/nilai**: ring kehadiran + `LinearProgressIndicator` nilai (`akademik_screen.dart:447,660`) — satu-satunya indikator progres di aplikasi.
- **Chip**: `StatusChip` khusus status pembayaran (`common_widgets.dart:33-57`), `ChoiceChip` filter History (tema chip di `app_theme.dart:101-113`), plus chip manual (hari, rata-rata, ruang, header santri).

### 3.7 Konsistensi desain antarhalaman **[Kode]**

- Kerangka sama (AppBar + padding halaman + kartu + bottom bar) sehingga halaman terasa satu keluarga.
- Perbedaan pola judul bagian: `SectionTitle` dipakai Bayar & History; Akademik memakai `_SectionHeader` berikon; Dashboard memakai `Text` manual untuk "Pengumuman" dan kartu gradasi tanpa judul bagian. Hasil akhirnya mirip, tetapi berasal dari tiga implementasi berbeda.
- Perbedaan perlakuan mode gelap untuk teks muted (§3.1) adalah perbedaan antarhalaman yang paling terlihat dari kode.

---

## 4. Evaluasi UX

### 4.1 Kemudahan navigasi **[Kode + Test]**

- Lima tujuan selalu terlihat sebagai label teks + ikon (bukan ikon saja), dengan tombol tengah "Bayar" yang menonjol; status aktif dibaca lewat tiga isyarat sekaligus (warna aksen, ikon terisi, garis indikator pendek — `modern_bottom_bar.dart:232-266`).
- Perpindahan antar-tab instan tanpa transisi halaman (indeks `IndexedStack`); keadaan tab dipertahankan (pilihan pembayaran, filter History, preferensi switch tidak reset saat berpindah) **[Kode]**.
- Dashboard menyediakan jalan pintas kedua ke tab yang sama (menu cepat + tombol "Pilih Cara Bayar") — memperpendek jalur ke tugas utama (bayar), tetapi juga menggandakan penamaan tujuan yang sama di dua tempat (_MenuCepat_ vs bottom bar, termasuk ikon Bayar yang berbeda — §3.5).
- Tidak ada riwayat navigasi: tombol Back sistem **[Visual]** (lihat §1.5). Pencarian bantuan "di mana saya" dibantu judul AppBar yang selalu berubah mengikuti tab (`main_shell.dart:27-33,41`).

### 4.2 Kemudahan memahami fungsi setiap menu **[Kode]**

- Label menu berbahasa pengguna: Dashboard (ringkasan), Akademik (data akademik — judul AppBar memperjelas label tab "Akademik"), Bayar (wallet di tengah), History (riwayat), Pengaturan (roda gigi). Setiap halaman memberi judul bagian yang deskriptif ("Tagihan belum dibayar", "Cara pembayaran", "Kehadiran bulan ini", "Nilai terakhir").
- Istilah campuran Inggris/Indonesia (`Dashboard`, `History`, `Cash`) konsisten dengan kosakata yang dipakai di seluruh aplikasi, tetapi bisa menjadi catatan lokalisasi bila target pengguna memerlukan Bahasa Indonesia penuh **[Visual]** (uji pemahaman pengguna).
- Placeholder ditandai jujur di UI: dialog Pengaturan menyatakan halaman "belum terhubung ke backend", instruksi Bank Al-Amien menyebut nomor rekening "menyusul", dan SnackBar notifikasi menyebut "data contoh". Kejujuran ini terverifikasi di teks kode; risiko kebingungannya **[Visual]** (badge "2" pada ikon notifikasi kontras dengan pesan "belum ada notifikasi baru").

### 4.3 Responsivitas **[Kode + Test]**

- Bottom bar: `SafeArea` + margin minimum 16/12, lebar maksimal 560px dan rata tengah di layar lebar (`modern_bottom_bar.dart:49-59`); tinggi slot 86px termasuk tombol melayang, dan ruangnya dicadangkan layout oleh `Scaffold` (konten tidak tertutup bar).
- **[Test]** test kedua memompa aplikasi pada 360×740 dan 1280×800: seluruh label menu ditemukan, tab Bayar dan kembali ke Dashboard dapat ditekan, tanpa exception overflow yang dilaporkan test pada ukuran tersebut.
- Batas yang terbukti dari kode: lebar **konten halaman tidak dibatasi** (tidak ada `ConstrainedBox`/kembaran `maxWidth` di kelima layar), sehingga di tablet/desktop web kartu membentang selebar layar **[Kode]**; penilaian kenyamanannya **[Visual]**.
- **Belum teruji oleh test** (tidak ada test yang memompanya pada ukuran sempit): halaman Akademik (timeline, ring+legenda, baris predikat — lebar kolom skor tetap 44px, `akademik_screen.dart:675-701`), daftar History dengan `trailing` dua baris (`history_screen.dart:150-161`), dan Dashboard selain jalur di test. Statusnya: **perlu pengujian visual**, bukan dinyatakan bermasalah.

### 4.4 Pengalaman mobile vs desktop **[Kode]**

- **Mobile** adalah konteks desain utama yang terbukti dari kode: bottom bar jempol, daftar satu kolom, kartu penuh lebar, `SafeArea` bawah untuk gesture bar.
- **Desktop/Web**: pola yang sama dipertahankan — bottom bar melayang rata tengah (maks 560px) alih-alih sidebar/rail, halaman tetap satu kolom selebar viewport, AppBar selebar layar. Interaksi mouse memakai perilaku Material standar (hover/ripple bawaan `InkWell`). Kenyamanan pola "bottom bar di desktop" **[Visual]** perlu dinilai pengguna nyata.
- Mode gelap tersedia di semua halaman via switch Pengaturan, tetapi pilihan **tidak disimpan permanen**: state awal selalu terang (`lib/main.dart:18,27`) dan tidak ada package penyimpanan preferensi di `pubspec.yaml` — restart aplikasi mengembalikan tema terang dan switch notifikasi ke awal **[Kode]**.

### 4.5 Potensi masalah penggunaan **[Kode, sebagian Visual]**

1. **Alur Bayar berhenti di instruksi** — pengguna memilih tagihan+metode, membaca langkah, lalu tidak ada tindakan di aplikasi untuk menandai/membuktikan pembayaran; tautan "Sudah bayar? Lihat History" hanya berpindah tab dan data History tetap statis (`payment_screen.dart:233-239`; `dummy_data.dart:132-175`). Ini temuan UX terpenting dari kode.
2. **Data selalu contoh yang sama** — jadwal selalu "hari ini" yang sama, kehadiran/nilai/tagihan tidak berubah; risiko pengguna mengira informasi aktual bersifat **[Visual]/kontekstual**, tetapi dari kode kepastiannya statis.
3. **Badge notifikasi menyesatkan** — angka "2" permanen (`main_shell.dart:45-48`) sementara pesannya "belum ada notifikasi baru".
4. **Menu placeholder di Pengaturan** — 4 menu membuka dialog yang sama bahwa halaman belum terhubung backend; jujur, tetapi fungsi menu tersebut belum ada.
5. **Teks kecil 11–12px cukup banyak** (label tab, chip, keterangan) — keterbacaan pada device nyata **[Visual]**.
6. **Tidak ada input teks** — tidak ada pencarian, komentar, atau unggah bukti; bila fitur itu dibutuhkan, ini bukan cacat saat ini melainkan batas cakupan.
7. **Tidak ada keadaan loading/error** — sesuai data lokal statis; akan perlu dirancang ulang saat backend terhubung.

---

## 5. Komponen yang Perlu Diperhatikan

### 5.1 Bottom navigation (bukan sidebar) **[Kode]**

- Satu-satunya navigasi utama: `ModernBottomBar` (`lib/widgets/modern_bottom_bar.dart`), dipasang sekali di `MainShell` (`main_shell.dart:79-82`) — tidak ada duplikasi dan tidak ada `Drawer`/sidebar.
- Container: tinggi slot 86px, bar 66px radius 28, border + shadow lembut, `SafeArea` bawah. Tombol Bayar: lingkaran 58px gradasi teal, ikon wallet putih 27px, menonjol ke atas, efek tekan scale 0,92 + shadow berubah (200–250ms). Menu lain: ikon 24px outline→filled, label 11px, indikator garis 18×3px, `Semantics(button, selected)` pada semua item (`modern_bottom_bar.dart:117-120,220-224`).
- Tema `navigationBarTheme` di `app_theme.dart:62-83` kini **tidak terpakai** karena bar diganti widget kustom — kode tema sisa yang berpotensi membingungkan perawat kode.
- Keterbatasan yang terbukti: pada tablet/desktop bar tetap berupa pola mobile (rata tengah, maks 560px) sementara konten halaman melebar penuh — ketidakselarasan lebar bar vs konten perlu dinilai **[Visual]**.

### 5.2 Header & navbar **[Kode]**

- `AppBar` bersama di shell: judul dinamis per tab, ikon notifikasi dengan `Badge` "2" dan `tooltip`, divider bawah 1px (`main_shell.dart:40-64`).
- Tidak ada pencarian, menu overflow, avatar profil, atau aksi lain di AppBar. Judul AppBar adalah satu-satunya penanda posisi halaman selain tab aktif.

### 5.3 Dashboard **[Kode]**

- Komponen paling padat informasinya: sapaan, kartu identitas gradasi, kartu tagihan + CTA utama, 2 kartu statistik, menu cepat 4 lingkaran, pengumuman.
- Angka statistik di-hardcode di widget (`92%`, `86,6`, `22 hari hadir`, `5 mata pelajaran` — `dashboard_screen.dart:194-208`) terpisah dari sumber di Akademik (kehadiran konstanta lokal `akademik_screen.dart:412-415`; rata-rata dihitung `akademik_screen.dart:574-578`). Saat ini nilainya **kebetulan sama**, tetapi tidak ada satu sumber kebenaran — perubahan data di satu tempat bisa membuat Dashboard dan Akademik tidak sinkron.

### 5.4 Form input **[Kode]**

- **Tidak ada form teks**: tidak ada `TextField`, `TextFormField`, maupun dropdown (0 hasil pencarian kode).
- Kontrol isian yang tersedia: centang tagihan (`CheckboxListTile` Bayar), pilihan metode kartu-radio kustom (Bayar), switch (Pengaturan), chip filter (History). Tidak ada validasi, label bantuan field, atau pesan error karena tidak ada input bebas.

### 5.5 Tabel data **[Kode]**

- Tidak ada tabel. Representasi tabular memakai daftar kartu/baris: jadwal (timeline), nilai (baris skor), riwayat (ListTile), kehadiran (ring + legenda) di Akademik. Pengurutan selalu mengikuti urutan data contoh di sumbernya.

### 5.6 Modal & dropdown **[Kode]**

- **Modal**: hanya `AlertDialog` di Pengaturan (informasi placeholder + konfirmasi keluar) — 2 pemanggilan `showDialog` (`settings_screen.dart:23-67`). Tidak ada bottom sheet, dialog loading, atau dialog konfirmasi pembayaran.
- **Dropdown**: tidak ada.
- **SnackBar**: notifikasi AppBar (`main_shell.dart:50-55`) dan keluar contoh (`settings_screen.dart:66`).

### 5.7 Halaman login **[Kode]**

- **Tidak ada** halaman/autentikasi apa pun: aplikasi langsung masuk ke Dashboard; tidak ada dependensi auth/session di `pubspec.yaml`, tidak ada form login, dan tombol Keluar di Pengaturan secara eksplisit berstatus contoh. Seluruh "pengguna" adalah satu profil wali contoh statis (`dummy_data.dart:100-109`).

### 5.8 Komponen lain yang relevan **[Kode]**

- **Kartu identitas gradasi** (Dashboard & Akademik): pola sama (gradasi teal, avatar inisial) dengan dua implementasi terpisah.
- **Timeline jadwal & ring kehadiran**: komponen visual khas Akademik (satu-satunya penggunaan `CircularProgressIndicator`/`LinearProgressIndicator` dalam aplikasi).
- **StatusChip**: dipakai History (`common_widgets.dart:33-57`).
- **Empty state**: hanya History filter kosong (`history_screen.dart:110-120`); Bayar memiliki pesan total-nol (`payment_screen.dart:227-232`).
- **Aset & ikon aplikasi**: file ikon platform ada (Android mipmap & iOS AppIcon), tetapi memakai penamaan template Flutter; apakah isinya masih ikon bawaan Flutter atau sudah kustom **[Visual]** — tidak terverifikasi dari kode teks.

---

## 6. Struktur Teknis

### 6.1 Lokasi file halaman & komponen **[Kode]**

| Komponen | Lokasi |
|---|---|
| Entry point & `MaterialApp` | `lib/main.dart:6-33` |
| Tema & palet | `lib/app/app_theme.dart` (116 baris) |
| Model & data contoh | `lib/data/dummy_data.dart` (210 baris) |
| Shell (AppBar + tab + bar) | `lib/screens/main_shell.dart` (85 baris) |
| Bottom bar kustom | `lib/widgets/modern_bottom_bar.dart` (272 baris) |
| Dashboard | `lib/screens/dashboard_screen.dart` (357 baris) |
| Data Akademik | `lib/screens/akademik_screen.dart` (718 baris) |
| Bayar | `lib/screens/payment_screen.dart` (299 baris) |
| History | `lib/screens/history_screen.dart` (171 baris) |
| Pengaturan | `lib/screens/settings_screen.dart` (225 baris) |
| Widget bersama (`SectionTitle`, `StatusChip`) | `lib/widgets/common_widgets.dart` (57 baris) |
| Test widget | `test/widget_test.dart` (79 baris, 2 test) |
| Konfigurasi Web | `web/index.html`, `web/manifest.json` |
| Label aplikasi Android/iOS | `android/app/src/main/AndroidManifest.xml:3`, `ios/Runner/Info.plist` (`CFBundleDisplayName`) |

### 6.2 File styling **[Kode]**

- Satu-satunya sumber styling aplikasi: `lib/app/app_theme.dart` (token `AppColors` + `ThemeData`).
- Tidak ada CSS/tema terpisah untuk aplikasi; `web/index.html` hanya berisi kerangka HTML template Flutter (judul/meta masih bawaan template — §7.1).

### 6.3 Komponen yang dipakai berulang **[Kode]**

- `SectionTitle` — Bayar & History (`common_widgets.dart:6`).
- `StatusChip` — History (`common_widgets.dart:33`).
- `formatRupiah()` — Dashboard, Bayar, History (`dummy_data.dart:8-16`).
- Pola kartu-list: `Card(margin: 0)` + `ListTile`/baris + `Divider(height: 1)` dipakai di Dashboard (pengumuman), Akademik (nilai), History, Pengaturan.
- Pola header gradasi teal + avatar inisial: Dashboard (`_KartuSantri`) dan Akademik (`_HeaderSantri`).
- Callback pindah tab (`onGoToTab`) dipakai menu cepat & tombol Dashboard.

### 6.4 Potensi duplikasi / inkonsistensi **[Kode]**

1. **Judul bagian tiga implementasi**: `SectionTitle` (bersama) vs `_SectionHeader` Akademik (`akademik_screen.dart:27-66`) vs judul manual Dashboard (`dashboard_screen.dart:329-334`).
2. **Header gradasi dua implementasi** dengan struktur mirip (Dashboard vs Akademik).
3. **Chip manual berulang**: chip header (`akademik_screen.dart:170-193`), chip hari (`:251-272`), chip rata-rata (`:607-621`), `StatusChip` (`common_widgets.dart:41-55`) — semuanya `Container` buatan sendiri, bukan satu komponen chip bersama.
4. **Sumber angka ganda**: statistik Dashboard hardcoded vs konstanta/hitungan Akademik (§5.3).
5. **Tema tak terpakai**: `navigationBarTheme` (`app_theme.dart:62-83`) tidak lagi memengaruhi widget apa pun karena bottom bar kini kustom.
6. **Benefit positifnya**: file terpisah per halaman membuat perubahan terisolasi — Akademik (718 baris) adalah kandidat pecah file bila nanti dikembangkan, tetapi saat ini bukan masalah UX.

---

## 7. Catatan Permasalahan

> Semua butir di bagian ini **[Kode]** kecuali yang ditandai **[Visual]**. Lokasi file diberikan agar mudah ditindaklanjuti pada tahap perbaikan.

### 7.1 Identitas & metadata web belum selaras

- Judul tab browser masih `wali_santri` (`web/index.html:32`), meta description masih *"A new Flutter project."* (`web/index.html:21`), `apple-mobile-web-app-title` masih `wali_santri` (`:26`).
- `web/manifest.json:2-8`: `name`/`short_name` masih `wali_santri`, deskripsi template, dan warna tema biru `#0175C2` — berbeda dari palet teal aplikasi.
- Android/iOS sudah memakai nama tampil **WaliSantri** (`AndroidManifest.xml:3`; `Info.plist` `CFBundleDisplayName`), jadi ketidakkonsistenan ini khusus permukaan Web.

### 7.2 Alur Bayar berhenti di instruksi

- Tidak ada langkah konfirmasi/penyelesaian dan tidak ada perubahan data setelah "membayar" (`payment_screen.dart` secara keseluruhan; data History statis di `dummy_data.dart:132-175`).
- Nomor rekening Bank Al-Amien masih placeholder teks (`payment_screen.dart:257-258`).
- Dampak UX: pengguna tidak mendapat tanda terima/status di dalam aplikasi; verifikasi pembayaran sepenuhnya manual di luar aplikasi (bukti transfer / kwitansi bendahara).

### 7.3 Isyarat yang tidak konsisten / menyesatkan

- Badge notifikasi selalu "2" (`main_shell.dart:45-48`) padahal pesannya "Belum ada notifikasi baru" (`:52`) — angka dan pesan bertentangan.
- Empat menu Pengaturan membuka dialog placeholder yang sama (`settings_screen.dart:23-40`); sebagai tahap contoh ini jujur, tetapi dari sudut UX menu-menu tersebut belum berfungsi.
- Chip **"Hari ini"** dan sapaan *"…hari ini"* bersifat statis — jadwal yang tampil selalu sama setiap hari (`akademik_screen.dart:263`; `dashboard_screen.dart:28`).
- Ikon Bayar tidak sama antara menu cepat Dashboard (`payments_outlined`) dan tombol tengah (`account_balance_wallet_outlined`) — §3.5.

### 7.4 Konsistensi visual yang perlu dirapikan

- Teks abu `#6B7280` untuk teks sekunder dipakai tanpa varian mode gelap di mayoritas layar, sementara Akademik & bottom bar menyesuaikan (§3.1). Audit kontrasnya **[Visual]**.
- Tiga implementasi judul bagian (§6.4.1) dan chip manual berulang (§6.4.3) berisiko drift visual saat satu diubah.
- `navigationBarTheme` tak terpakai (`app_theme.dart:62-83`) — bukan masalah tampilan, tetapi sumber kebingungan styling.

### 7.5 Kepadatan & kekosongan

- **Pengaturan** isinya paling sedikit (profil + 2 switch + 4 menu placeholder + tombol keluar, `settings_screen.dart:71-191`) — pada layar tinggi **[Visual]** halaman berpotensi terasa kosong di bagian bawah; belum ada bukti visual.
- **Dashboard** adalah halaman terpadat (6 blok dalam satu `ListView`, `dashboard_screen.dart:19-41`) — hirarki CTA tagihan jelas, tetapi **[Visual]** perlu dipastikan urutan baca tidak terasa ramai di layar kecil.
- **Akademik** panjang (header + timeline 4 kartu + ring + 5 baris nilai dalam satu guliran) — wajar untuk halaman informasi, tidak dinilai bermasalah dari kode.

### 7.6 Responsif — yang terbukti vs yang belum

- Terbukti **[Test]**: tidak ada overflow yang dilaporkan test pada 360×740 (Dashboard→Bayar) dan 1280×800 (kembali ke Dashboard) untuk jalur yang diuji di `test/widget_test.dart:56-79`.
- **Belum terbukti [Visual]**:
  - Akademik pada lebar HP kecil (kolom skor 44px tetap, `akademik_screen.dart:675`; ring 104px + legenda).
  - History `trailing` dua baris pada lebar kecil (`history_screen.dart:150-161`).
  - Tampilan tablet/desktop: konten halaman melebar penuh sementara bottom bar dibatasi 560px (§4.3).
  - Mode gelap pada kelima halaman (teks muted §3.1) dan verhouding teks 11px di device nyata.
  - Perilaku tombol Back Android (§1.5).

### 7.7 Hal yang belum ada sama sekali (bukan kerusakan, batas cakupan)

- Login/autentikasi & sesi pengguna (§5.7).
- Integrasi backend/API (data masih `dummy_data.dart`, ada `TODO` di `:1-6`).
- Form teks, pencarian, filter tanggal, dropdown, unggah bukti bayar.
- Penyimpanan preferensi (tema/switch reset tiap aplikasi dibuka ulang — §4.4).
- Aksesibilitas eksplisit di luar bottom bar (`Semantics` hanya di `modern_bottom_bar.dart:117,220`; kontrol Material lain mengandalkan semantik bawaan).
- Golden/visual regression test & integration test (test yang ada hanya 2 widget test fungsional).

---

## 8. Kesimpulan

### 8.1 Ringkasan kondisi UI/UX saat ini

WaliSantri saat ini adalah **kerangka aplikasi Flutter lima tab yang rapi dan konsisten secara dasar**: satu tema Material 3 dengan palet teal SAS yang terpusat, `AppBar` bersama, bottom navigation melayang modern dengan tombol Bayar tengah yang menonjol, lima halaman satu kolom berbasis kartu dengan data contoh statis, mode gelap yang berfungsi dalam sesi, dan dua widget test yang menjaga jalur navigasi utama tetap bekerja. Dashboard dan Akademik adalah halaman dengan pengembangan visual terdalam (kartu gradasi, timeline, ring kehadiran, skor berpredikat); Bayar adalah alur pilih-tagihan → pilih metode (Bank Al-Amien/Cash) → instruksi; History dan Pengaturan lebih sederhana — History sudah berfungsi sebagai daftar berfilter, Pengaturan masih menampung menu placeholder yang dinyatakan terus terang. Keterbatasan utamanya bukan pada kerapian visual dasar, melainkan pada **belum adanya fungsi ujung-ke-ujung** (login, data nyata, penyelesaian pembayaran) dan **belum adanya verifikasi visual** (tidak ada screenshot/tester visual di project).

### 8.2 Prioritas perbaikan (berdasarkan dampak pengguna)

| Prioritas | Perbaikan | Alasan dampak | Lokasi utama |
|---|---|---|---|
| 1 | Selesaikan alur Bayar: konfirmasi pembayaran, pencatatan, dan status di History (gantikan instruksi statis) | Tugas inti aplikasi saat ini berhenti di tengah jalan (§7.2) | `lib/screens/payment_screen.dart`, `lib/data/dummy_data.dart` |
| 2 | Hubungkan data nyata & login wali (gantikan dummy), termasuk nomor rekening resmi Bank Al-Amien | Seluruh konten contoh; kepercayaan pengguna bergantung pada kebenaran data (§5.7, §7.2) | `lib/data/dummy_data.dart:1-6`, instruksi `payment_screen.dart:257-258` |
| 3 | Perjelas isyarat yang menyesatkan: badge notifikasi, menu placeholder Pengaturan, label "Hari ini" statis | Mengurangi kebingungan & kesan aplikasi rusak (§7.3) | `main_shell.dart:45-55`, `settings_screen.dart:23-40`, `akademik_screen.dart:263` |
| 4 | Uji visual & responsif per halaman (HP kecil, tablet, desktop, mode gelap) lalu batasi lebar konten di layar lebar | Sebagian besar halaman belum pernah dibuktikan tampil baik di luar jalur test (§7.6) | kelima layar di `lib/screens/` |
| 5 | Samakan identitas Web: judul, deskripsi, nama manifest, warna tema | Permukaan web masih menampilkan nama/warna template (§7.1) | `web/index.html`, `web/manifest.json` |
| 6 | Unifikasi token visual: judul bagian, chip, dan teks muted mode gelap; hapus tema tak terpakai | Mencegah drift antarhalaman & risiko kontras (§3.1, §6.4) | `app_theme.dart:62-83`, `common_widgets.dart`, `akademik_screen.dart:27-66` |
| 7 | Satukan sumber statistik Dashboard–Akademik; jadwal sadar tanggal | Menghindari angka berbeda antarhalaman di masa depan (§5.3) | `dashboard_screen.dart:194-208`, `akademik_screen.dart:412-415,574-578` |
| 8 | Simpan preferensi (mode gelap, notifikasi) agar tidak reset | Kenyamanan penggunaan berulang (§4.4) | `lib/main.dart:18,27`, `settings_screen.dart:21` |
| 9 | Tambahkan test visual/golden & cakupan layar untuk Akademik/History | Dokumentasi ini menandai banyak hal [Visual] karena belum ada bukti gambar (§7.6) | `test/widget_test.dart` |

### 8.3 Penutup

Dokumen ini sengaja memisahkan *terbukti di kode* dari *perlu pengujian visual* agar tahap redesign berikutnya tidak mengasumsikan kondisi yang belum diperiksa. Langkah verifikasi visual yang disarankan sebelum redesign: tangkap screenshot kelima halaman pada (a) HP kecil ±360px terang/gelap, (b) tablet ±800–1280px, dan (c) desktop web — lalu tandai ulang butir-butir **[Visual]** di §3–§7 dengan bukti gambar.
