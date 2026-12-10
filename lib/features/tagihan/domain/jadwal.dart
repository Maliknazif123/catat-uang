// Perhitungan tanggal jatuh tempo. Sengaja dipisah dari database dan
// tampilan supaya mudah dites (lihat test/jadwal_test.dart).

import '../../../core/database/tables.dart';

/// Jumlah hari dalam suatu bulan. Contoh: Februari 2027 -> 28.
int jumlahHari(int tahun, int bulan) => DateTime(tahun, bulan + 1, 0).day;

/// Membuat tanggal dengan hari tertentu. Kalau bulannya lebih pendek,
/// dipakai hari terakhir bulan itu. Contoh: hari 31 di Februari -> 28/29.
DateTime tanggalAman(int tahun, int bulan, int hari) {
  // DateTime otomatis merapikan bulan ke-13 menjadi Januari tahun depan.
  final awal = DateTime(tahun, bulan);
  final maks = jumlahHari(awal.year, awal.month);
  return DateTime(awal.year, awal.month, hari > maks ? maks : hari);
}

/// Jatuh tempo berikutnya setelah dibayar. Null kalau tidak berulang.
DateTime? jatuhTempoBerikutnya({
  required DateTime jatuhTempo,
  required Perulangan perulangan,
  required int hariAcuan,
}) {
  switch (perulangan) {
    case Perulangan.bulanan:
      return tanggalAman(jatuhTempo.year, jatuhTempo.month + 1, hariAcuan);
    case Perulangan.mingguan:
      return DateTime(jatuhTempo.year, jatuhTempo.month, jatuhTempo.day + 7);
    case Perulangan.sekali:
      return null;
  }
}

/// Selisih hari dari hari ini ke jatuh tempo.
/// 0 = hari ini, 3 = tiga hari lagi, -2 = sudah lewat dua hari.
int sisaHari(DateTime jatuhTempo, {DateTime? sekarang}) {
  final s = sekarang ?? DateTime.now();
  // Pakai UTC supaya perhitungan hari tidak terganggu jam.
  final a = DateTime.utc(s.year, s.month, s.day);
  final b = DateTime.utc(jatuhTempo.year, jatuhTempo.month, jatuhTempo.day);
  return b.difference(a).inDays;
}

/// Teks status untuk ditampilkan, misalnya "3 hari lagi".
String labelSisaHari(int sisa) {
  if (sisa == 0) return 'Hari ini';
  if (sisa == 1) return 'Besok';
  if (sisa > 1) return '$sisa hari lagi';
  return 'Lewat ${-sisa} hari';
}

String labelPerulangan(Perulangan p) => switch (p) {
      Perulangan.bulanan => 'Tiap bulan',
      Perulangan.mingguan => 'Tiap minggu',
      Perulangan.sekali => 'Sekali',
    };
