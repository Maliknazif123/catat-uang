// Perhitungan untuk grafik di beranda. Fungsi murni supaya mudah dites.

import '../../../core/database/app_database.dart';
import '../../tagihan/domain/jadwal.dart';

/// Total pengeluaran per kategori, urut dari yang terbesar.
List<({int kategoriId, int total})> pengeluaranPerKategori(Iterable<TransaksiData> daftar) {
  final peta = <int, int>{};
  for (final t in daftar) {
    if (t.jenis != JenisTransaksi.pengeluaran) continue;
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
        PengeluaranMingguan(
          label: i < 4 ? '${i * 7 + 1}-${i * 7 + 7}' : '29-$hariTerakhir',
          total: total[i],
        ),
  ];
}
