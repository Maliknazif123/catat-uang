import 'package:catat_uang/core/database/tables.dart';
import 'package:catat_uang/features/tagihan/domain/jadwal.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('jatuhTempoBerikutnya', () {
    test('bulanan maju satu bulan', () {
      expect(
        jatuhTempoBerikutnya(jatuhTempo: DateTime(2026, 12, 10), perulangan: Perulangan.bulanan, hariAcuan: 10),
        DateTime(2027, 1, 10),
      );
    });

    test('tanggal 31 jadi akhir Februari, lalu kembali ke 31', () {
      final feb = jatuhTempoBerikutnya(
        jatuhTempo: DateTime(2027, 1, 31),
        perulangan: Perulangan.bulanan,
        hariAcuan: 31,
      );
      expect(feb, DateTime(2027, 2, 28));
      final mar = jatuhTempoBerikutnya(jatuhTempo: feb!, perulangan: Perulangan.bulanan, hariAcuan: 31);
      expect(mar, DateTime(2027, 3, 31));
    });

    test('tahun kabisat', () {
      expect(
        jatuhTempoBerikutnya(jatuhTempo: DateTime(2028, 1, 30), perulangan: Perulangan.bulanan, hariAcuan: 30),
        DateTime(2028, 2, 29),
      );
    });

    test('mingguan maju 7 hari melewati pergantian tahun', () {
      expect(
        jatuhTempoBerikutnya(jatuhTempo: DateTime(2026, 12, 28), perulangan: Perulangan.mingguan, hariAcuan: 28),
        DateTime(2027, 1, 4),
      );
    });

    test('sekali tidak punya jadwal berikutnya', () {
      expect(
        jatuhTempoBerikutnya(jatuhTempo: DateTime(2026, 12, 28), perulangan: Perulangan.sekali, hariAcuan: 28),
        isNull,
      );
    });
  });

  test('sisaHari dan labelnya', () {
    final sekarang = DateTime(2026, 12, 10, 21, 30);
    expect(sisaHari(DateTime(2026, 12, 10), sekarang: sekarang), 0);
    expect(sisaHari(DateTime(2026, 12, 13), sekarang: sekarang), 3);
    expect(sisaHari(DateTime(2026, 12, 8), sekarang: sekarang), -2);
    expect(labelSisaHari(0), 'Hari ini');
    expect(labelSisaHari(1), 'Besok');
    expect(labelSisaHari(3), '3 hari lagi');
    expect(labelSisaHari(-2), 'Lewat 2 hari');
  });
}
