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

const List<NilaiMapel> nilaiContoh = [
  NilaiMapel(mapel: 'Matematika', nilai: 88),
  NilaiMapel(mapel: 'Bahasa Arab', nilai: 92),
  NilaiMapel(mapel: 'Fiqih', nilai: 90),
  NilaiMapel(mapel: 'IPA', nilai: 84),
  NilaiMapel(mapel: 'Bahasa Inggris', nilai: 79),
];
