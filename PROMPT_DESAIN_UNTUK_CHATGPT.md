# Prompt Desain untuk ChatGPT — WaliSantri

**Cara pakai:** lampirkan file ini ke ChatGPT, atau copy seluruh bagian mulai
dari judul "PROMPT MULAI DI SINI" ke bawah, lalu kirim sebagai pesan.
Isinya sudah lengkap: konteks aplikasi, inventaris menu & halaman saat ini,
aturan yang tidak boleh diubah, dan format jawaban yang diminta.

---

## PROMPT MULAI DI SINI

Kamu adalah **UI/UX designer senior** untuk aplikasi mobile. Tolong buatkan
**konsep redesign tampilan (visual design)** untuk aplikasi kami, **WaliSantri**,
dengan aturan keras di bagian bawah. Jawabanmu dalam **Bahasa Indonesia**.

### 1. Konteks aplikasi

- **WaliSantri** adalah aplikasi Flutter (Material Design 3) untuk orang
  tua/wali santri di pondok pesantren (konteks: Pondok Pesantren Al-Amien).
  Penggunanya kebanyakan orang tua berusia 35–60 tahun, jadi keterbacaan teks,
  kontras warna, dan ukuran target sentuh yang besar itu penting.
- Bahasa antarmuka: Bahasa Indonesia (beberapa label Inggris dipertahankan,
  persis seperti inventaris di bawah).
- Aplikasi bersifat mobile-first, tetapi juga dibuka di tablet/desktop/web;
  lebar konten dibatasi maks ±760px dan bottom bar maks ±560px.
- Ada mode terang dan mode gelap (diubah dari halaman Pengaturan).
- Data di bawah ini adalah data **contoh** — gunakan apa adanya (nama,
  nominal, tanggal) dalam mockup/desainmu, jangan mengganti isinya.

### 2. INVENTARIS MENU & HALAMAN SAAT INI (jangan diubah)

Bottom navigation bersifat **melayang (floating)**, berbentuk bar membulat
dengan bayangan lembut, dan tombol **Bayar** di tengah berupa lingkaran
menonjol ke atas. Urutan dan label menu **persis** sebagai berikut —
persis lima tab, tidak boleh ditambah, dikurangi, diganti nama, atau
diurutkan ulang:

| # | Label tab (bottom bar) | Judul AppBar saat tab aktif | Isi halaman |
|---|---|---|---|
| 1 | Dashboard | Dashboard | Kartu santri digital, tagihan terdekat, ringkasan kehadiran & nilai, menu pintasan, pengumuman |
| 2 | Akademik | Data Akademik | Profil santri, menu pembayaran Akademik, jadwal hari ini, kehadiran bulan ini, nilai terakhir |
| 3 | Bayar (tengah, lingkaran) | Pembayaran | Alur bayar 2 tahap (penjelasan di §3) |
| 4 | History | History | Total sudah dibayar + daftar riwayat dengan filter |
| 5 | Pengaturan | Pengaturan | Profil wali, preferensi (notifikasi, mode gelap), bantuan & informasi, keluar |

Di AppBar kanan ada ikon lonceng notifikasi (badge "2") di semua tab; itu
tetap ada (perilakunya saat ini hanya menampilkan pesan contoh).

Isi tiap halaman **persis** sebagai berikut, berurutan dari atas ke bawah:

**Dashboard**
1. Sapaan: "Assalamu'alaikum, H. Abdul Rahman" + subjudul kabar santri hari ini.
2. Kartu Santri Digital (latar hijau emerald gelap): avatar inisial "AF",
   nama **Ahmad Fauzi Rahman**, "NIS 2024-001 • Kelas IX-A".
3. Kartu Tagihan Terdekat: ikon pembayaran, label "Belum dibayar",
   **SPP Desember 2026** jatuh tempo 10 Desember 2026, nominal **Rp450.000**,
   tombol **"Pilih Cara Bayar"** yang pindah ke tab Bayar.
4. Ringkasan Akademik (2 kartu kecil berdampingan): "Kehadiran bulan ini
   92% — 22 hari hadir" dan "Rata-rata nilai 86,6 — 5 mata pelajaran".
5. Menu Cepat (4 lingkaran ikon): Akademik, Bayar, History, Pengaturan —
   masing-masing pindah ke tabnya.
6. Pengumuman: 2 item (pembayaran SPP Desember; pertemuan wali santri
   Sabtu 19 Desember 2026 pukul 09.00 di aula pondok).

**Data Akademik**
1. Header santri (latar hijau emerald gelap): avatar inisial, nama, NIS,
   chip Kelas IX-A / TA 2026/2027 / Asrama Al-Farabi - Kamar 12, kotak
   detail Wali Kelas (Ust. Muhammad Ridwan) dan Tahun Ajaran.
2. **Menu Pembayaran Akademik**: daftar tagihan Akademik belum dibayar —
   SPP Desember 2026 (Rp450.000) dan Kitab & LKS Semester Ganjil
   (Rp75.000) — total Rp525.000, chip "Belum dibayar", dan tombol
   **"Bayar Tagihan Akademik"** yang membuka tab Bayar dengan kategori
   Akademik langsung terpilih.
3. Jadwal Hari Ini (timeline 4 pelajaran): Matematika 07.00–08.30
   (Ust. Siti Aminah, Kelas IX-A); Bahasa Arab 08.30–10.00
   (Ust. Yusuf Hamdan, Kelas IX-A); Fiqih 10.15–11.45
   (Ust. Muhammad Ridwan, Masjid); IPA 13.00–14.30
   (Ustdzh. Dewi Lestari, Lab IPA).
4. Kehadiran Bulan Ini: grafik lingkaran 92% hadir, legenda Hadir 22 hari /
   Izin 1 hari / Sakit 1 hari, dan bar bertumpuk proporsional.
5. Nilai Terakhir: 5 mata pelajaran dengan progress bar dan predikat —
   Matematika 88 (B), Bahasa Arab 92 (A), Fiqih 90 (A), IPA 84 (B),
   Bahasa Inggris 79 (C), plus chip "Rata-rata 86,6".

**Pembayaran (tab Bayar)** — alur dua tahap, persis seperti ini:

1. **Tahap 1 — Pilih kategori.** Di awal hanya ada **dua kartu kategori
   bersampingan (grid 2 kolom, tinggi sama)**: **Akademik** (ikon sekolah,
   ringkasan "2 tagihan belum dibayar • Rp525.000") dan **Dapur**
   (ikon restoran, ringkasan "1 tagihan belum dibayar • Rp300.000").
   Sebelum kategori dipilih, daftar tagihan dan cara bayar **tidak tampil**;
   hanya ada petunjuk "Pilih kategori Akademik atau Dapur untuk melihat
   tagihan yang belum dibayar."
2. **Tahap 2 — Tagihan + cara bayar + total.** Setelah kategori dipilih,
   tekanannya berubah per kategori ("Tagihan Akademik belum dibayar" /
   "Tagihan Dapur belum dibayar"), lengkap dengan tombol **"Ganti"** untuk
   kembali memilih kategori:
   - Akademik: SPP Desember 2026 (Rp450.000, tempo 10 Des 2026) dan
     Kitab & LKS Semester Ganjil (Rp75.000, tempo 15 Des 2026).
   - Dapur: Biaya Makan Santri Desember 2026 (Rp300.000, tempo 10 Des 2026).
   - Tagihan dapat dipilih beberapa sekaligus dengan checkbox; tagihan
     pertama otomatis tercentang.
   - **Cara pembayaran** (2 kartu radio, harus tetap ada): **Bank Al-Amien**
     (transfer ke rekening pondok) dan **Cash (Tunai)** (bayar tunai di
     kantor bendahara pondok).
   - **Total pembayaran** dan metode terpilih, lalu instruksi bernomor
     3 langkah yang berbeda per metode, serta tautan teks
     "Sudah bayar? Lihat History" yang pindah ke tab History.

**History**
1. Kartu "Total sudah dibayar" — **Rp1.700.000**.
2. Filter chip: Semua (6), Lunas (5), Menunggu (1) — hanya satu aktif.
3. Daftar riwayat: SPP November 2026 (Rp450.000, Lunas, Bank Al-Amien),
   Asrama November 2026 (Rp300.000, Lunas, Cash), SPP Oktober 2026
   (Rp450.000, Lunas), Infaq pembangunan (Rp50.000, Lunas), SPP September
   2026 (Rp450.000, Lunas), SPP Desember 2026 (Rp450.000, Menunggu).
   Setiap baris punya ikon status, tanggal • metode, nominal, dan chip
   status Lunas/Menunggu. Ada keadaan kosong bila filter tidak berisi.

**Pengaturan**
1. Kartu profil wali: "H. Abdul Rahman — Ayah kandung dari Ahmad Fauzi Rahman".
2. Akun: menu "Profil wali santri".
3. Preferensi: switch **"Notifikasi pembayaran"** (ingatkan tagihan sebelum
   jatuh tempo) dan switch **"Mode gelap"** yang berfungsi penuh.
4. Bantuan & Informasi: "Bahasa" (trailing: Indonesia), "Bantuan & dukungan",
   "Tentang WaliSantri" (trailing: v1.0.0).
5. Tombol **"Keluar"** (outline merah) dengan dialog konfirmasi.

### 3. ATURAN KERAS — hal yang TIDAK BOLEH diubah sama sekali

1. **Struktur menu tidak berubah:** tetap tepat 5 tab bottom navigation,
   dengan urutan, label, dan judul AppBar persis tabel di §2. Tombol Bayar
   tetap di tengah berbentuk lingkaran menonjol.
2. Tidak ada tab/halaman/menu baru, tidak ada yang dihapus, digabung,
   dipindah antartab, atau diganti namanya. Setiap bagian pada inventaris
   §2 harus tetap ada di halaman yang sama.
3. Alur Bayar tetap dua tahap: pilih kategori (Akademik/Dapur berdampingan)
   → tagihan kategori itu + cara bayar + total + instruksi. Filter kategori
   tetap hanya menampilkan tagihan kategori terpilih.
4. Pembayaran **tanpa QR code sama sekali** — bukan QRIS, bukan scan apa pun.
   Metode tetap hanya Bank Al-Amien (transfer) dan Cash (tunai).
5. Menu pembayaran di halaman Akademik beserta tombolnya tetap ada dan
   perilakunya tetap membuka Bayar berkategori Akademik.
6. Nama label, nominal, tanggal, dan data contoh pada §2 tetap dipakai apa
   adanya dalam desain/mockup.
7. Jika memberi contoh struktur widget/kode, struktur navigasi dan
   halaman harus sama persis dengan §2 — jangan merombak arsitektur menu.

### 4. Yang BOLEH diubah / dikembangkan (visual design saja)

- Palet warna (termasuk versi terang & gelap), gradasi, dan pasangan
  kontrasnya — saat ini dominan hijau emerald (`#059669`, gelap `#065F46`,
  terang `#10B981`, aksen lembut `#ECFDF5`); boleh diusulkan penyegaran
  selama tetap terasa "hijau terpercaya khas pesantren" dan terbaca baik.
- Tipografi: hierarki ukuran/ketebalan teks, keterbacaan untuk orang tua.
- Spacing, padding, radius sudut, bayangan/elevasi kartu, gaya border.
- Gaya komponen: kartu, chip/tag, tombol (filled/outline/text), switch,
  checkbox, progress bar, grafik kehadiran, timeline jadwal, dan bottom bar
  (tetap melayang + lingkaran Bayar di tengah).
- Dekorasi pendukung secukupnya (mis. pola halus pada kartu santri)
  selama tidak mengorbankan keterbacaan dan performa.
- Keadaan kosong (empty state), keadaan terpilih/tercentang, dan varian
  mode gelap untuk setiap komponen di atas.
- Jika sistem desainmu lebih rapi, struktur section di dalam satu halaman
  boleh diberi penekanan visual berbeda — tetapi semua section pada §2
  tetap tampil di halaman yang sama; jangan memindahkannya ke halaman lain.

### 5. Format jawaban yang kuminta

1. **Audit singkat** desain saat ini berdasarkan §2 (kekuatan + kelemahan
   visual), tanpa menyentuh struktur menunya.
2. **Konsep visual** redesign: kata kunci suasana, dan alasan singkatnya
   untuk audiens orang tua/wali santri.
3. **Design tokens** dalam tabel: warna (terang & gelap, beserta fungsinya),
   tipografi (skala ukuran), spacing, radius, dan bayangan.
4. **Desain per halaman** mengikuti urutan §2: untuk setiap halaman,
   jelaskan tampilan visual tiap section. Cantumkan label dengan teks
   persis seperti pada inventaris.
5. **Spesifikasi komponen kunci:** kartu santri digital, kartu kategori
   Akademik/Dapur (grid 2 kolom), kartu pilihan metode bayar, chip status
   Lunas/Menunggu, tombol Bayar lingkaran tengah, progress nilai, dan
   grafik kehadiran — masing-masing untuk mode terang dan gelap.
6. **Checklist kepatuhan:** tabel pemetaan "Menu/section lama → desain baru"
   yang membuktikan tidak ada menu yang hilang, berubah nama, berubah
   urutan, atau berpindah halaman.
7. **Dilarang mengusulkan** perubahan tab, nama menu, alur pembayaran,
   atau penambahan QR/QRIS. Jika menurutmu ada masalah mendasar di struktur,
   tuliskan di satu paragraf terakhir terpisah dengan judul jelas
   "Catatan di luar lingkup (tidak diterapkan): …" — selain itu, patuhi §3.

Jawaban harus cukup detail untuk langsung dapat diterjemahkan menjadi
mockup per halaman (mobile, lebar konten maks ±760px) dan spesifikasi
visual per komponen, untuk mode terang dan gelap.

## PROMPT SELESAI
