// Menentukan ekspresi dan kalimat Koko di beranda berdasarkan kondisi keuangan.

import '../../../core/database/app_database.dart';
import '../../../core/widgets/koko.dart';
import '../../anggaran/data/anggaran_repository.dart';
import '../../cuaca/domain/cuaca.dart';
import '../../tagihan/domain/jadwal.dart';

class PesanKoko {
  const PesanKoko(this.ekspresi, this.teks, [this.aksesori = AksesoriKoko.tidakAda]);
  final EkspresiKoko ekspresi;
  final String teks;
  final AksesoriKoko aksesori;

  PesanKoko pakai(AksesoriKoko a) => PesanKoko(ekspresi, teks, a);
}

/// Barang yang dipakai Koko. [cuaca] null = cuaca tidak diketahui (fitur
/// cuaca mati), jadi hanya waktu yang dipakai.
AksesoriKoko aksesoriKoko(WaktuHari waktu, Cuaca? cuaca) {
  if (cuaca == Cuaca.hujan) return AksesoriKoko.payung;
  if (waktu == WaktuHari.malam) return AksesoriKoko.topiTidur;
  if (waktu == WaktuHari.siang && cuaca == Cuaca.cerah) return AksesoriKoko.kacamata;
  return AksesoriKoko.tidakAda;
}

/// Urutan prioritas: anggaran lewat > anggaran hampir habis >
/// tagihan mendesak > hujan > belum mencatat hari ini > sapaan cuaca/waktu.
/// Aksesori Koko selalu mengikuti cuaca dan waktu.
PesanKoko tentukanPesanKoko({
  required List<StatusAnggaran> anggaran,
  required List<TagihanData> tagihanAktif,
  required bool sudahMencatatHariIni,
  required DateTime sekarang,
  Cuaca? cuaca,
  bool penggunaBaru = false,
}) {
  final waktu = waktuHari(sekarang);
  if (penggunaBaru && anggaran.isEmpty && tagihanAktif.isEmpty) {
    return const PesanKoko(
      EkspresiKoko.senang,
      'Halo, aku Koko! Yuk mulai catat bareng 👋',
    ).pakai(aksesoriKoko(waktu, cuaca));
  }
  return _pesanUtama(
    anggaran,
    tagihanAktif,
    sudahMencatatHariIni,
    sekarang,
    waktu,
    cuaca,
  ).pakai(aksesoriKoko(waktu, cuaca));
}

PesanKoko _pesanUtama(
  List<StatusAnggaran> anggaran,
  List<TagihanData> tagihanAktif,
  bool sudahMencatatHariIni,
  DateTime sekarang,
  WaktuHari waktu,
  Cuaca? cuaca,
) {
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
  if (cuaca == Cuaca.hujan) {
    return const PesanKoko(EkspresiKoko.senang, 'Hujan nih, jajan online jangan kalap ya ☔');
  }
  if (!sudahMencatatHariIni) {
    return PesanKoko(
      EkspresiKoko.biasa,
      waktu == WaktuHari.malam
          ? 'Sebelum tidur, catat pengeluaran hari ini dulu yuk'
          : 'Sudah catat pengeluaran hari ini?',
    );
  }
  return switch ((waktu, cuaca)) {
    (WaktuHari.siang, Cuaca.cerah) => const PesanKoko(
      EkspresiKoko.senang,
      'Panas terik! Es teh boleh, asal tetap hemat 😎',
    ),
    (WaktuHari.pagi, Cuaca.cerah) => const PesanKoko(EkspresiKoko.senang, 'Pagi cerah, semangat hemat hari ini! ☀️'),
    (_, Cuaca.berawan) => const PesanKoko(EkspresiKoko.senang, 'Mendung nih, pas buat rebahan hemat di rumah ☁️'),
    (WaktuHari.malam, _) => const PesanKoko(EkspresiKoko.senang, 'Catatan hari ini beres, selamat istirahat 🌙'),
    _ => const PesanKoko(EkspresiKoko.senang, 'Dompet aman, mantap! ✨'),
  };
}
