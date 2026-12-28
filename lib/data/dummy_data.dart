// Data contoh sementara.
//
// TODO: ganti isi file ini dengan respons API dari backend SAS
// (mis. `GET /wali-santri/dashboard`, `/tagihan`, `/riwayat-pembayaran`)
// saat endpoint-nya sudah tersedia. Struktur modelnya sengaja dibuat
// sederhana agar mudah dipetakan dari JSON nanti.

String formatRupiah(int nominal) {
  final digits = nominal.abs().toString();
  final buffer = StringBuffer(nominal < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return 'Rp${buffer.toString()}';
}

class Santri {
  const Santri({
    required this.nama,
    required this.nis,
    required this.kelas,
    required this.waliKelas,
    required this.tahunAjaran,
    required this.asrama,
    required this.namaWali,
    required this.hubunganWali,
  });

  final String nama;
  final String nis;
  final String kelas;
  final String waliKelas;
  final String tahunAjaran;
  final String asrama;
  final String namaWali;
  final String hubunganWali;

  String get inisial {
    final parts = nama.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    return (parts.first[0] + (parts.length > 1 ? parts[1][0] : ''))
        .toUpperCase();
  }
}

/// Kategori tagihan — langkah pertama di halaman Bayar: wali memilih
/// Akademik atau Dapur, baru daftar tagihan kategori itu yang tampil.
enum KategoriTagihan { akademik, dapur }

extension KategoriTagihanLabel on KategoriTagihan {
  String get label => switch (this) {
    KategoriTagihan.akademik => 'Akademik',
    KategoriTagihan.dapur => 'Dapur',
  };
}

class Tagihan {
  const Tagihan({
    required this.id,
    required this.label,
    required this.nominal,
    required this.jatuhTempo,
    required this.kategori,
  });

  final String id;
  final String label;
  final int nominal;
  final String jatuhTempo;
  final KategoriTagihan kategori;
}

enum StatusPembayaran { lunas, menunggu }

class RiwayatPembayaran {
  const RiwayatPembayaran({
    required this.label,
    required this.tanggal,
    required this.metode,
    required this.nominal,
    required this.status,
  });

  final String label;
  final String tanggal;
  final String metode;
  final int nominal;
  final StatusPembayaran status;
}

/// Kategori notifikasi di Pusat Notifikasi — menentukan ilustrasi
/// SVG dan warna aksen kartunya.
enum KategoriNotifikasi { tagihan, pembayaran, akademik, kehadiran, pengumuman }

extension KategoriNotifikasiLabel on KategoriNotifikasi {
  String get label => switch (this) {
    KategoriNotifikasi.tagihan => 'Tagihan',
    KategoriNotifikasi.pembayaran => 'Pembayaran',
    KategoriNotifikasi.akademik => 'Akademik',
    KategoriNotifikasi.kehadiran => 'Kehadiran',
    KategoriNotifikasi.pengumuman => 'Pengumuman',
  };
}

/// Satu notifikasi untuk wali santri (data contoh sementara, sama
/// seperti data lain di file ini — nanti dipetakan dari respons API).
class Notifikasi {
  const Notifikasi({
    required this.id,
    required this.judul,
    required this.isi,
    required this.waktu,
    required this.kategori,
    required this.sudahDibaca,
  });

  final String id;
  final String judul;
  final String isi;

  /// Label waktu tampil, mis. "Hari ini • 08.00" atau "Kemarin • 19.30".
  final String waktu;
  final KategoriNotifikasi kategori;
  final bool sudahDibaca;

  Notifikasi copyWith({bool? sudahDibaca}) => Notifikasi(
    id: id,
    judul: judul,
    isi: isi,
    waktu: waktu,
    kategori: kategori,
    sudahDibaca: sudahDibaca ?? this.sudahDibaca,
  );
}

class JadwalPelajaran {
  const JadwalPelajaran({
    required this.jam,
    required this.mapel,
    required this.guru,
    required this.ruang,
  });

  final String jam;
  final String mapel;
  final String guru;
  final String ruang;
}

class NilaiMapel {
  const NilaiMapel({required this.mapel, required this.nilai});

  final String mapel;
  final double nilai;
}

/// Status kehadiran santri pada satu pertemuan pelajaran.
enum StatusKehadiranHarian { hadir, izin, sakit }

extension StatusKehadiranHarianLabel on StatusKehadiranHarian {
  String get label => switch (this) {
    StatusKehadiranHarian.hadir => 'Hadir',
    StatusKehadiranHarian.izin => 'Izin',
    StatusKehadiranHarian.sakit => 'Sakit',
  };
}

/// Absensi satu mata pelajaran pada satu tanggal pertemuan.
class AbsensiHarian {
  const AbsensiHarian({required this.tanggal, required this.status});

  /// Tanggal pertemuan, mis. "Selasa, 1 Desember 2026".
  final String tanggal;
  final StatusKehadiranHarian status;
}

/// Kehadiran per mata pelajaran selama satu bulan — satu entri per
/// mata pelajaran yang ada di [jadwalContoh], agar bagian kehadiran
/// di halaman Akademik mengikuti jadwal pelajarannya.
///
/// Hitungan [totalPertemuan]/[hadir]/[izin]/[sakit] diturunkan dari
/// [riwayat] (daftar absensi per tanggal), supaya ringkasan di kartu
/// Kehadiran dan daftar tanggal di halaman detail selalu konsisten.
class KehadiranMapel {
  const KehadiranMapel({required this.mapel, required this.riwayat});

  final String mapel;

  /// Absensi per tanggal pertemuan bulan ini, urut dari tanggal awal.
  final List<AbsensiHarian> riwayat;

  int get totalPertemuan => riwayat.length;

  int _hitung(StatusKehadiranHarian status) =>
      riwayat.where((a) => a.status == status).length;

  int get hadir => _hitung(StatusKehadiranHarian.hadir);
  int get izin => _hitung(StatusKehadiranHarian.izin);
  int get sakit => _hitung(StatusKehadiranHarian.sakit);

  /// Fraksi kehadiran 0–1; 0 bila belum ada pertemuan (guard data API kosong).
  double get fraksiHadir =>
      totalPertemuan == 0 ? 0 : (hadir / totalPertemuan).clamp(0.0, 1.0);
}

const Santri santriContoh = Santri(
  nama: 'Ahmad Fauzi Rahman',
  nis: '2024-001',
  kelas: 'IX-A',
  waliKelas: 'Ust. Muhammad Ridwan',
  tahunAjaran: '2026/2027',
  asrama: 'Asrama Al-Farabi - Kamar 12',
  namaWali: 'H. Abdul Rahman',
  hubunganWali: 'Ayah kandung',
);

/// Status kehadiran santri hari ini untuk kartu "Kehadiran hari ini"
/// di Dashboard (contoh; nanti dari API absensi harian).
const StatusKehadiranHarian statusKehadiranHariIniContoh =
    StatusKehadiranHarian.hadir;

/// Ringkasan kehadiran bulan ini — satu sumber untuk Dashboard & Akademik.
const int hadirContoh = 22;
const int izinContoh = 1;
const int sakitContoh = 1;
const int totalHariEfektifContoh = hadirContoh + izinContoh + sakitContoh;

/// Format desimal ala Indonesia, mis. 86.6 -> "86,6".
String formatDesimal(double nilai) =>
    nilai.toStringAsFixed(1).replaceAll('.', ',');

const List<Tagihan> tagihanContoh = [
  Tagihan(
    id: 'SPP-2026-12',
    label: 'SPP Desember 2026',
    nominal: 450000,
    jatuhTempo: '10 Desember 2026',
    kategori: KategoriTagihan.akademik,
  ),
  Tagihan(
    id: 'KITAB-2026-12',
    label: 'Kitab & LKS Semester Ganjil',
    nominal: 75000,
    jatuhTempo: '15 Desember 2026',
    kategori: KategoriTagihan.akademik,
  ),
  Tagihan(
    id: 'DAPUR-2026-12',
    label: 'Biaya Makan Santri Desember 2026',
    nominal: 300000,
    jatuhTempo: '10 Desember 2026',
    kategori: KategoriTagihan.dapur,
  ),
];

const List<RiwayatPembayaran> riwayatContoh = [
  RiwayatPembayaran(
    label: 'SPP November 2026',
    tanggal: '8 November 2026',
    metode: 'Bank Al-Amien',
    nominal: 450000,
    status: StatusPembayaran.lunas,
  ),
  RiwayatPembayaran(
    label: 'Asrama November 2026',
    tanggal: '8 November 2026',
    metode: 'Cash',
    nominal: 300000,
    status: StatusPembayaran.lunas,
  ),
  RiwayatPembayaran(
    label: 'SPP Oktober 2026',
    tanggal: '7 Oktober 2026',
    metode: 'Bank Al-Amien',
    nominal: 450000,
    status: StatusPembayaran.lunas,
  ),
  RiwayatPembayaran(
    label: 'Infaq pembangunan',
    tanggal: '7 Oktober 2026',
    metode: 'Cash',
    nominal: 50000,
    status: StatusPembayaran.lunas,
  ),
  RiwayatPembayaran(
    label: 'SPP September 2026',
    tanggal: '5 September 2026',
    metode: 'Bank Al-Amien',
    nominal: 450000,
    status: StatusPembayaran.lunas,
  ),
  RiwayatPembayaran(
    label: 'SPP Desember 2026',
    tanggal: 'Menunggu pembayaran',
    metode: 'Bank Al-Amien',
    nominal: 450000,
    status: StatusPembayaran.menunggu,
  ),
];

/// Contoh notifikasi wali santri, urut terbaru di atas. Dua yang
/// teratas belum dibaca (sesuai badge lonceng di beranda utama).
const List<Notifikasi> notifikasiContoh = [
  Notifikasi(
    id: 'notif-spp-desember',
    judul: 'Tagihan SPP Desember akan jatuh tempo',
    isi:
        'SPP Desember 2026 sebesar Rp450.000 jatuh tempo '
        '10 Desember 2026. Silakan bayar lewat menu Bayar.',
    waktu: 'Hari ini • 08.00',
    kategori: KategoriNotifikasi.tagihan,
    sudahDibaca: false,
  ),
  Notifikasi(
    id: 'notif-pembayaran-diterima',
    judul: 'Pembayaran diterima',
    isi:
        'Pembayaran SPP November 2026 sebesar Rp450.000 via '
        'Bank Al-Amien telah diterima. Terima kasih.',
    waktu: 'Kemarin • 19.30',
    kategori: KategoriNotifikasi.pembayaran,
    sudahDibaca: false,
  ),
  Notifikasi(
    id: 'notif-pertemuan-wali',
    judul: 'Pertemuan wali santri',
    isi:
        'Pertemuan wali santri dilaksanakan Sabtu, '
        '19 Desember 2026 pukul 09.00 di aula pondok.',
    waktu: 'Kemarin • 07.15',
    kategori: KategoriNotifikasi.pengumuman,
    sudahDibaca: true,
  ),
  Notifikasi(
    id: 'notif-kehadiran',
    judul: 'Keterangan kehadiran Ahmad Fauzi Rahman',
    isi:
        'Ahmad Fauzi Rahman tercatat izin pada pelajaran '
        'Matematika hari ini. Detailnya ada di halaman Akademik.',
    waktu: 'Senin • 07.05',
    kategori: KategoriNotifikasi.kehadiran,
    sudahDibaca: true,
  ),
  Notifikasi(
    id: 'notif-biaya-makan',
    judul: 'Tagihan biaya makan Desember',
    isi:
        'Biaya Makan Santri Desember 2026 sebesar Rp300.000 '
        'akan jatuh tempo 10 Desember 2026.',
    waktu: '9 Des 2026 • 08.00',
    kategori: KategoriNotifikasi.tagihan,
    sudahDibaca: true,
  ),
  Notifikasi(
    id: 'notif-cash-diterima',
    judul: 'Pembayaran tunai diterima',
    isi:
        'Pembayaran tunai Asrama November 2026 sebesar Rp300.000 '
        'telah diterima bendahara pondok.',
    waktu: '8 Nov 2026 • 10.20',
    kategori: KategoriNotifikasi.pembayaran,
    sudahDibaca: true,
  ),
];

const List<JadwalPelajaran> jadwalContoh = [
  JadwalPelajaran(
    jam: '07.00 - 08.30',
    mapel: 'Matematika',
    guru: 'Ust. Siti Aminah',
    ruang: 'Kelas IX-A',
  ),
  JadwalPelajaran(
    jam: '08.30 - 10.00',
    mapel: 'Bahasa Arab',
    guru: 'Ust. Yusuf Hamdan',
    ruang: 'Kelas IX-A',
  ),
  JadwalPelajaran(
    jam: '10.15 - 11.45',
    mapel: 'Fiqih',
    guru: 'Ust. Muhammad Ridwan',
    ruang: 'Masjid',
  ),
  JadwalPelajaran(
    jam: '13.00 - 14.30',
    mapel: 'IPA',
    guru: 'Ustdzh. Dewi Lestari',
    ruang: 'Lab IPA',
  ),
];

const _namaHari = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];
const _namaBulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

/// Bangun daftar absensi contoh selama [totalPertemuan] pertemuan,
/// mulai Selasa, 1 Desember 2026, melewati hari Minggu. [ketidakhadiran]
/// memetakan nomor urut pertemuan (0-based) ke statusnya; pertemuan
/// lain otomatis berstatus hadir. Nanti diganti daftar tanggal dari API.
List<AbsensiHarian> _absensiContoh({
  required int totalPertemuan,
  Map<int, StatusKehadiranHarian> ketidakhadiran = const {},
}) {
  final hasil = <AbsensiHarian>[];
  var tanggal = DateTime(2026, 12, 1);
  while (hasil.length < totalPertemuan) {
    if (tanggal.weekday != DateTime.sunday) {
      final urutan = hasil.length;
      hasil.add(
        AbsensiHarian(
          tanggal:
              '${_namaHari[tanggal.weekday - 1]}, ${tanggal.day} '
              '${_namaBulan[tanggal.month - 1]} ${tanggal.year}',
          status: ketidakhadiran[urutan] ?? StatusKehadiranHarian.hadir,
        ),
      );
    }
    tanggal = tanggal.add(const Duration(days: 1));
  }
  return hasil;
}

/// Contoh kehadiran per mata pelajaran bulan ini. Urutan dan nama
/// mapelnya mengikuti [jadwalContoh] (Matematika, Bahasa Arab, Fiqih, IPA);
/// jam tampilannya diambil dari jadwal yang bersangkutan. Hitungan
/// hadir/izin/sakit tiap mapel diturunkan dari daftar tanggal di
/// [KehadiranMapel.riwayat] — Matematika izin pada pertemuan ke-10,
/// Bahasa Arab sakit pada pertemuan ke-14, IPA izin pada pertemuan ke-5.
final List<KehadiranMapel> kehadiranPerMapelContoh = [
  KehadiranMapel(
    mapel: 'Matematika',
    riwayat: _absensiContoh(
      totalPertemuan: 18,
      ketidakhadiran: const {9: StatusKehadiranHarian.izin},
    ),
  ),
  KehadiranMapel(
    mapel: 'Bahasa Arab',
    riwayat: _absensiContoh(
      totalPertemuan: 20,
      ketidakhadiran: const {13: StatusKehadiranHarian.sakit},
    ),
  ),
  KehadiranMapel(mapel: 'Fiqih', riwayat: _absensiContoh(totalPertemuan: 12)),
  KehadiranMapel(
    mapel: 'IPA',
    riwayat: _absensiContoh(
      totalPertemuan: 14,
      ketidakhadiran: const {4: StatusKehadiranHarian.izin},
    ),
  ),
];

const List<NilaiMapel> nilaiContoh = [
  NilaiMapel(mapel: 'Matematika', nilai: 88),
  NilaiMapel(mapel: 'Bahasa Arab', nilai: 92),
  NilaiMapel(mapel: 'Fiqih', nilai: 90),
  NilaiMapel(mapel: 'IPA', nilai: 84),
  NilaiMapel(mapel: 'Bahasa Inggris', nilai: 79),
];
