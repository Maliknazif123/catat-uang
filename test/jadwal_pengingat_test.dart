import 'package:catat_uang/core/database/app_database.dart';
import 'package:catat_uang/features/pengingat/domain/jadwal_pengingat.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

TagihanData _tagihan({required DateTime jatuhTempo, bool aktif = true}) => TagihanData(
      id: 7,
      nama: 'Listrik',
      nominal: 350000,
      kategoriId: 1,
      jatuhTempo: jatuhTempo,
      hariAcuan: jatuhTempo.day,
      perulangan: Perulangan.bulanan,
      tenorDibayar: 0,
      aktif: aktif,
      catatan: '',
    );

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  test('H-3, H-1, dan hari H jam 08.00', () {
    final j = jadwalUntukTagihan(_tagihan(jatuhTempo: DateTime(2026, 12, 20)),
        sekarang: DateTime(2026, 12, 10));
    expect(j.map((e) => e.waktu), [
      DateTime(2026, 12, 17, 8),
      DateTime(2026, 12, 19, 8),
      DateTime(2026, 12, 20, 8),
    ]);
    expect(j.map((e) => e.id), [70, 71, 72]);
    expect(j.first.judul, 'Listrik jatuh tempo 3 hari lagi');
    expect(j.last.judul, 'Listrik jatuh tempo hari ini');
    expect(j.first.isi, contains('Rp350.000'));
  });

  test('pengingat yang sudah lewat tidak dijadwalkan', () {
    final j = jadwalUntukTagihan(_tagihan(jatuhTempo: DateTime(2026, 12, 11)),
        sekarang: DateTime(2026, 12, 10, 9));
    // H-3 (8 Des) dan H-1 (10 Des 08.00) sudah lewat; tersisa hari H.
    expect(j.map((e) => e.waktu), [DateTime(2026, 12, 11, 8)]);
  });

  test('tagihan selesai tidak punya pengingat', () {
    expect(
      jadwalUntukTagihan(_tagihan(jatuhTempo: DateTime(2026, 12, 20), aktif: false),
          sekarang: DateTime(2026, 12, 10)),
      isEmpty,
    );
  });

  test('pengingat melewati pergantian bulan', () {
    final j = jadwalUntukTagihan(_tagihan(jatuhTempo: DateTime(2027, 1, 1)),
        sekarang: DateTime(2026, 12, 10));
    expect(j.first.waktu, DateTime(2026, 12, 29, 8));
  });
}
