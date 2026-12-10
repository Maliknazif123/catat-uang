import 'package:catat_uang/core/database/app_database.dart';
import 'package:catat_uang/core/widgets/koko.dart';
import 'package:catat_uang/features/anggaran/data/anggaran_repository.dart';
import 'package:catat_uang/features/beranda/domain/pesan_koko.dart';
import 'package:catat_uang/features/beranda/domain/statistik.dart';
import 'package:catat_uang/features/cuaca/domain/cuaca.dart';
import 'package:flutter_test/flutter_test.dart';

TransaksiData _t(int nominal, DateTime tanggal) => TransaksiData(
  id: 0,
  jenis: JenisTransaksi.pengeluaran,
  nominal: nominal,
  kategoriId: 1,
  catatan: '',
  tanggal: tanggal,
  dibuatPada: tanggal,
);

const _makan = KategoriData(
  id: 1,
  nama: 'Makan',
  ikon: 'makan',
  warna: 0,
  jenis: JenisTransaksi.pengeluaran,
  bawaan: true,
  urutan: 0,
);

TagihanData _tagihan(DateTime jatuhTempo) => TagihanData(
  id: 1,
  nama: 'Internet',
  nominal: 300000,
  kategoriId: 1,
  jatuhTempo: jatuhTempo,
  hariAcuan: jatuhTempo.day,
  perulangan: Perulangan.bulanan,
  tenorDibayar: 0,
  aktif: true,
  catatan: '',
);

void main() {
  final sekarang = DateTime(2026, 12, 10, 19);

  group('hariBeruntun', () {
    test('menghitung hari berturut-turut sampai hari ini', () {
      final t = [DateTime(2026, 12, 10, 8), DateTime(2026, 12, 9), DateTime(2026, 12, 8), DateTime(2026, 12, 6)];
      expect(hariBeruntun(t, sekarang), 3);
    });
    test('belum mencatat hari ini: streak dari kemarin tetap dihitung', () {
      expect(hariBeruntun([DateTime(2026, 12, 9), DateTime(2026, 12, 8)], sekarang), 2);
    });
    test('putus dua hari = 0', () {
      expect(hariBeruntun([DateTime(2026, 12, 7)], sekarang), 0);
    });
    test('melewati pergantian bulan', () {
      final t = [DateTime(2026, 12, 1), DateTime(2026, 11, 30), DateTime(2026, 11, 29)];
      expect(hariBeruntun(t, DateTime(2026, 12, 1)), 3);
    });
  });

  group('perubahanPeriodeSama', () {
    test('hanya membandingkan sampai tanggal yang sama', () {
      final ini = [_t(80000, DateTime(2026, 12, 5))];
      final lalu = [_t(100000, DateTime(2026, 11, 3)), _t(500000, DateTime(2026, 11, 25))];
      expect(perubahanPeriodeSama(bulanIni: ini, bulanLalu: lalu, sekarang: sekarang), -20);
    });
    test('bulan lalu kosong = null', () {
      expect(
        perubahanPeriodeSama(bulanIni: [_t(1, DateTime(2026, 12, 1))], bulanLalu: const [], sekarang: sekarang),
        isNull,
      );
    });
  });

  group('tentukanPesanKoko', () {
    test('anggaran lewat paling penting', () {
      final p = tentukanPesanKoko(
        anggaran: const [StatusAnggaran(kategori: _makan, batas: 100, terpakai: 120)],
        tagihanAktif: [_tagihan(DateTime(2026, 12, 10))],
        sudahMencatatHariIni: false,
        sekarang: sekarang,
      );
      expect(p.ekspresi, EkspresiKoko.kaget);
      expect(p.teks, contains('Makan'));
    });
    test('tagihan jatuh tempo besok', () {
      final p = tentukanPesanKoko(
        anggaran: const [StatusAnggaran(kategori: _makan, batas: 100, terpakai: 10)],
        tagihanAktif: [_tagihan(DateTime(2026, 12, 11))],
        sudahMencatatHariIni: true,
        sekarang: sekarang,
      );
      expect(p.ekspresi, EkspresiKoko.khawatir);
      expect(p.teks, 'Internet jatuh tempo besok');
    });
    test('belum mencatat lalu semua aman', () {
      expect(
        tentukanPesanKoko(
          anggaran: const [],
          tagihanAktif: const [],
          sudahMencatatHariIni: false,
          sekarang: sekarang,
        ).ekspresi,
        EkspresiKoko.biasa,
      );
      expect(
        tentukanPesanKoko(
          anggaran: const [],
          tagihanAktif: const [],
          sudahMencatatHariIni: true,
          sekarang: sekarang,
        ).ekspresi,
        EkspresiKoko.senang,
      );
    });
  });

  group('Koko ikut cuaca', () {
    PesanKoko pesan(int jam, Cuaca? cuaca, {bool sudah = true, List<StatusAnggaran> anggaran = const []}) =>
        tentukanPesanKoko(
          anggaran: anggaran,
          tagihanAktif: const [],
          sudahMencatatHariIni: sudah,
          sekarang: DateTime(2026, 12, 10, jam),
          cuaca: cuaca,
        );

    test('hujan: payung dan pesan hujan', () {
      final p = pesan(14, Cuaca.hujan, sudah: false);
      expect(p.aksesori, AksesoriKoko.payung);
      expect(p.teks, contains('Hujan nih'));
    });
    test('siang cerah: kacamata; malam: topi tidur', () {
      expect(pesan(12, Cuaca.cerah).aksesori, AksesoriKoko.kacamata);
      expect(pesan(21, Cuaca.cerah).aksesori, AksesoriKoko.topiTidur);
      expect(pesan(21, null).aksesori, AksesoriKoko.topiTidur);
    });
    test('cuaca tidak diketahui: tanpa kacamata', () {
      expect(pesan(12, null).aksesori, AksesoriKoko.tidakAda);
    });
    test('peringatan anggaran tetap menang, tapi payung tetap dipakai', () {
      final p = pesan(14, Cuaca.hujan, anggaran: const [StatusAnggaran(kategori: _makan, batas: 100, terpakai: 150)]);
      expect(p.ekspresi, EkspresiKoko.kaget);
      expect(p.aksesori, AksesoriKoko.payung);
    });
  });
}
