// Menentukan ekspresi dan kalimat Koko di beranda berdasarkan kondisi keuangan.

import '../../../core/database/app_database.dart';
import '../../../core/widgets/koko.dart';
import '../../anggaran/data/anggaran_repository.dart';
import '../../tagihan/domain/jadwal.dart';

class PesanKoko {
  const PesanKoko(this.ekspresi, this.teks);
  final EkspresiKoko ekspresi;
  final String teks;
}

/// Urutan prioritas: anggaran lewat > anggaran hampir habis >
/// tagihan mendesak > belum mencatat hari ini > semua aman.
PesanKoko tentukanPesanKoko({
  required List<StatusAnggaran> anggaran,
  required List<TagihanData> tagihanAktif,
  required bool sudahMencatatHariIni,
  required DateTime sekarang,
}) {
  for (final a in anggaran) {
    if (a.level == LevelAnggaran.terlampaui) {
      return PesanKoko(EkspresiKoko.kaget, 'Waduh, anggaran ${a.kategori.nama} sudah lewat batas!');
    }
  }
  for (final a in anggaran) {
    if (a.level == LevelAnggaran.hampirHabis) {
      return PesanKoko(EkspresiKoko.khawatir, 'Anggaran ${a.kategori.nama} hampir habis, pelan-pelan ya');
    }
  }
  for (final t in tagihanAktif) {
    final sisa = sisaHari(t.jatuhTempo, sekarang: sekarang);
    if (sisa < 0) return PesanKoko(EkspresiKoko.khawatir, '${t.nama} sudah lewat jatuh tempo');
    if (sisa <= 1) {
      return PesanKoko(EkspresiKoko.khawatir, '${t.nama} jatuh tempo ${sisa == 0 ? 'hari ini' : 'besok'}');
    }
  }
  if (!sudahMencatatHariIni) {
    return const PesanKoko(EkspresiKoko.biasa, 'Sudah catat pengeluaran hari ini?');
  }
  return const PesanKoko(EkspresiKoko.senang, 'Dompet aman, mantap! ✨');
}
