// Perhitungan untuk grafik di beranda. Fungsi murni supaya mudah dites.

import '../../../core/database/app_database.dart';
import '../../tagihan/domain/jadwal.dart';

/// Total pengeluaran per kategori, urut dari yang terbesar.
List<({int kategoriId, int total})> pengeluaranPerKategori(Iterable<TransaksiData> daftar) =>
    totalPerKategori(daftar, JenisTransaksi.pengeluaran);

/// Total per kategori untuk [jenis] tertentu, urut dari yang terbesar.
List<({int kategoriId, int total})> totalPerKategori(Iterable<TransaksiData> daftar, JenisTransaksi jenis) {
  final peta = <int, int>{};
  for (final t in daftar) {
    if (t.jenis != jenis) continue;
    peta[t.kategoriId] = (peta[t.kategoriId] ?? 0) + t.nominal;
  }
  final hasil = [for (final e in peta.entries) (kategoriId: e.key, total: e.value)]
    ..sort((a, b) => b.total.compareTo(a.total));
  return hasil;
}

/// Pengeluaran per minggu dalam satu bulan.
/// Minggu 1 = tanggal 1-7, minggu 2 = 8-14, dst. Minggu 5 = 29 sampai akhir bulan.
class PengeluaranMingguan {
  const PengeluaranMingguan({required this.label, required this.total});
  final String label;
  final int total;
}

List<PengeluaranMingguan> pengeluaranPerMinggu(Iterable<TransaksiData> daftar, DateTime bulan) {
  final hariTerakhir = jumlahHari(bulan.year, bulan.month);
  final total = List<int>.filled(5, 0);
  for (final t in daftar) {
    if (t.jenis != JenisTransaksi.pengeluaran) continue;
    if (t.tanggal.year != bulan.year || t.tanggal.month != bulan.month) continue;
    final minggu = ((t.tanggal.day - 1) ~/ 7).clamp(0, 4);
    total[minggu] += t.nominal;
  }
  return [
    for (var i = 0; i < 5; i++)
      if (i < 4 || hariTerakhir > 28)
        PengeluaranMingguan(label: i < 4 ? '${i * 7 + 1}-${i * 7 + 7}' : '29-$hariTerakhir', total: total[i]),
  ];
}

/// Ringkasan satu bulan, dibandingkan dengan bulan sebelumnya.
class RingkasanBulanan {
  const RingkasanBulanan({
    required this.bulan,
    required this.pemasukan,
    required this.pengeluaran,
    required this.kategoriTerbesarId,
    required this.kategoriTerbesarTotal,
    required this.pengeluaranSebelumnya,
  });

  final DateTime bulan;
  final int pemasukan;
  final int pengeluaran;
  final int? kategoriTerbesarId;
  final int kategoriTerbesarTotal;
  final int pengeluaranSebelumnya;

  /// Perubahan pengeluaran dibanding bulan sebelumnya, dalam persen.
  /// Negatif = lebih hemat. Null kalau bulan sebelumnya tidak ada data.
  int? get perubahanPersen =>
      pengeluaranSebelumnya == 0 ? null : ((pengeluaran - pengeluaranSebelumnya) * 100 / pengeluaranSebelumnya).round();
}

RingkasanBulanan hitungRingkasanBulanan({
  required DateTime bulan,
  required Iterable<TransaksiData> transaksiBulan,
  required Iterable<TransaksiData> transaksiBulanSebelumnya,
}) {
  var masuk = 0, keluar = 0, keluarSebelumnya = 0;
  for (final t in transaksiBulan) {
    if (t.jenis == JenisTransaksi.pemasukan) {
      masuk += t.nominal;
    } else {
      keluar += t.nominal;
    }
  }
  for (final t in transaksiBulanSebelumnya) {
    if (t.jenis == JenisTransaksi.pengeluaran) keluarSebelumnya += t.nominal;
  }
  final perKategori = pengeluaranPerKategori(transaksiBulan);
  return RingkasanBulanan(
    bulan: bulan,
    pemasukan: masuk,
    pengeluaran: keluar,
    kategoriTerbesarId: perKategori.isEmpty ? null : perKategori.first.kategoriId,
    kategoriTerbesarTotal: perKategori.isEmpty ? 0 : perKategori.first.total,
    pengeluaranSebelumnya: keluarSebelumnya,
  );
}

/// Jumlah hari berturut-turut ada catatan, dihitung mundur dari hari ini.
/// Kalau hari ini belum mencatat, hitungan dimulai dari kemarin (rantai
/// belum putus sampai hari ini berakhir).
int hariBeruntun(Iterable<DateTime> tanggalTercatat, DateTime sekarang) {
  final hari = {for (final t in tanggalTercatat) DateTime(t.year, t.month, t.day)};
  var cek = DateTime(sekarang.year, sekarang.month, sekarang.day);
  if (!hari.contains(cek)) cek = DateTime(cek.year, cek.month, cek.day - 1);
  var jumlah = 0;
  while (hari.contains(cek)) {
    jumlah++;
    cek = DateTime(cek.year, cek.month, cek.day - 1);
  }
  return jumlah;
}

/// Perubahan pengeluaran bulan ini dibanding bulan lalu PADA PERIODE YANG
/// SAMA (tanggal 1 sampai tanggal hari ini), dalam persen.
/// Negatif = lebih hemat. Null kalau bulan lalu tidak ada pengeluaran.
int? perubahanPeriodeSama({
  required Iterable<TransaksiData> bulanIni,
  required Iterable<TransaksiData> bulanLalu,
  required DateTime sekarang,
}) {
  int jumlah(Iterable<TransaksiData> d) => d
      .where((t) => t.jenis == JenisTransaksi.pengeluaran && t.tanggal.day <= sekarang.day)
      .fold(0, (a, t) => a + t.nominal);
  final lalu = jumlah(bulanLalu);
  if (lalu == 0) return null;
  return ((jumlah(bulanIni) - lalu) * 100 / lalu).round();
}
