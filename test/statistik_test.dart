import 'package:catat_uang/core/database/app_database.dart';
import 'package:catat_uang/features/beranda/domain/statistik.dart';
import 'package:flutter_test/flutter_test.dart';

TransaksiData _t(int nominal, int kategori, DateTime tanggal, {JenisTransaksi jenis = JenisTransaksi.pengeluaran}) =>
    TransaksiData(
      id: 0,
      jenis: jenis,
      nominal: nominal,
      kategoriId: kategori,
      catatan: '',
      tanggal: tanggal,
      dibuatPada: tanggal,
    );

void main() {
  final daftar = [
    _t(20000, 1, DateTime(2027, 2, 1)),
    _t(60000, 2, DateTime(2027, 2, 8)),
    _t(30000, 1, DateTime(2027, 2, 28)),
    _t(9000000, 9, DateTime(2027, 2, 25), jenis: JenisTransaksi.pemasukan),
  ];

  test('pengeluaran per kategori, pemasukan diabaikan', () {
    final hasil = pengeluaranPerKategori(daftar);
    expect(hasil.map((e) => (e.kategoriId, e.total)), [(2, 60000), (1, 50000)]);
  });

  test('pengeluaran per minggu (Februari 28 hari = 4 minggu)', () {
    final hasil = pengeluaranPerMinggu(daftar, DateTime(2027, 2));
    expect(hasil.map((e) => e.label), ['1-7', '8-14', '15-21', '22-28']);
    expect(hasil.map((e) => e.total), [20000, 60000, 0, 30000]);
  });

  test('bulan 31 hari punya minggu ke-5', () {
    final hasil = pengeluaranPerMinggu([_t(10000, 1, DateTime(2026, 12, 31))], DateTime(2026, 12));
    expect(hasil.last.label, '29-31');
    expect(hasil.last.total, 10000);
  });

  test('ringkasan bulanan dibanding bulan sebelumnya', () {
    final r = hitungRingkasanBulanan(
      bulan: DateTime(2027, 2),
      transaksiBulan: daftar,
      transaksiBulanSebelumnya: [_t(200000, 1, DateTime(2027, 1, 5))],
    );
    expect(r.pengeluaran, 110000);
    expect(r.pemasukan, 9000000);
    expect(r.kategoriTerbesarId, 2);
    expect(r.kategoriTerbesarTotal, 60000);
    expect(r.perubahanPersen, -45);

    final tanpaPembanding = hitungRingkasanBulanan(
      bulan: DateTime(2027, 2),
      transaksiBulan: daftar,
      transaksiBulanSebelumnya: const [],
    );
    expect(tanpaPembanding.perubahanPersen, isNull);
  });
}
