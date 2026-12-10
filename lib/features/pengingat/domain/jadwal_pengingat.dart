// Menghitung kapan saja notifikasi pengingat tagihan harus muncul.
// Fungsi murni (tanpa plugin) supaya mudah dites.

import '../../../core/database/app_database.dart';
import '../../../core/format/rupiah.dart';

/// Jam pengingat: 08.00 pagi.
const jamPengingat = 8;

/// Pengingat dikirim 3 hari sebelum, 1 hari sebelum, dan pada hari H.
const hariSebelumJatuhTempo = [3, 1, 0];

class JadwalPengingat {
  const JadwalPengingat({required this.id, required this.waktu, required this.judul, required this.isi});

  /// Id unik notifikasi. Dibuat dari id tagihan supaya mudah dibatalkan.
  final int id;
  final DateTime waktu;
  final String judul;
  final String isi;
}

/// Semua pengingat untuk satu tagihan yang waktunya belum lewat.
List<JadwalPengingat> jadwalUntukTagihan(TagihanData t, {required DateTime sekarang}) {
  if (!t.aktif) return const [];
  final hasil = <JadwalPengingat>[];
  for (var i = 0; i < hariSebelumJatuhTempo.length; i++) {
    final h = hariSebelumJatuhTempo[i];
    final waktu = DateTime(t.jatuhTempo.year, t.jatuhTempo.month, t.jatuhTempo.day - h, jamPengingat);
    if (!waktu.isAfter(sekarang)) continue;
    final kapan = switch (h) {
      0 => 'hari ini',
      1 => 'besok',
      _ => '$h hari lagi',
    };
    hasil.add(
      JadwalPengingat(
        id: t.id * 10 + i,
        waktu: waktu,
        judul: '${t.nama} jatuh tempo $kapan',
        isi: 'Siapkan ${rupiah(t.nominal)}. Tekan "Sudah bayar" di aplikasi setelah membayar.',
      ),
    );
  }
  return hasil;
}

/// Id notifikasi ringkasan bulanan (jauh dari id tagihan).
const idNotifikasiRingkasan = 2000000000;

/// Notifikasi "ringkasan bulan lalu sudah siap" tanggal 1 bulan depan jam 08.00.
JadwalPengingat jadwalRingkasanBulanan({required DateTime sekarang, required String namaBulanIni}) {
  return JadwalPengingat(
    id: idNotifikasiRingkasan,
    waktu: DateTime(sekarang.year, sekarang.month + 1, 1, jamPengingat),
    judul: 'Ringkasan $namaBulanIni sudah siap 📊',
    isi: 'Lihat ke mana saja uangmu pergi bulan lalu. Buka Catat Uang.',
  );
}
