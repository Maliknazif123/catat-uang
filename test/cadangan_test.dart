import 'package:catat_uang/core/database/app_database.dart';
import 'package:catat_uang/features/cadangan/data/cadangan_berkas_io.dart';
import 'package:catat_uang/features/cadangan/data/cadangan_repository.dart';

import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('CSV: pemisah titik koma, tanda kutip untuk teks khusus', () {
    final t = [
      TransaksiData(
        id: 1,
        jenis: JenisTransaksi.pengeluaran,
        nominal: 25000,
        kategoriId: 1,
        catatan: 'Nasi; "padang"',
        tanggal: DateTime(2026, 12, 10),
        dibuatPada: DateTime(2026, 12, 10),
      ),
      TransaksiData(
        id: 2,
        jenis: JenisTransaksi.pemasukan,
        nominal: 8500000,
        kategoriId: 2,
        catatan: '',
        tanggal: DateTime(2026, 12, 1),
        dibuatPada: DateTime(2026, 12, 1),
      ),
    ];
    expect(
      buatCsv(t, {1: 'Makan', 2: 'Gaji'}),
      'Tanggal;Jenis;Kategori;Nominal;Catatan\r\n'
      '2026-12-10;Pengeluaran;Makan;25000;"Nasi; ""padang"""\r\n'
      '2026-12-01;Pemasukan;Gaji;8500000;\r\n',
    );
  });

  test('restore mengganti semua data dengan isi backup', () async {
    final sumber = AppDatabase.untukTes(NativeDatabase.memory());
    final tujuan = AppDatabase.untukTes(NativeDatabase.memory());
    addTearDown(sumber.close);
    addTearDown(tujuan.close);

    // Sumber (backup): kategori baru + 1 catatan + tagihan + anggaran.
    final kopi = await sumber
        .into(sumber.kategori)
        .insert(KategoriCompanion.insert(nama: 'Kopi', warna: 0xFF6D4C41, jenis: JenisTransaksi.pengeluaran));
    await sumber
        .into(sumber.transaksi)
        .insert(
          TransaksiCompanion.insert(
            jenis: JenisTransaksi.pengeluaran,
            nominal: 18000,
            kategoriId: kopi,
            tanggal: DateTime(2026, 12, 9),
          ),
        );
    await sumber.into(sumber.anggaran).insert(AnggaranCompanion.insert(kategoriId: Value(kopi), nominal: 300000));
    await sumber
        .into(sumber.tagihan)
        .insert(
          TagihanCompanion.insert(
            nama: 'Wifi',
            nominal: 300000,
            kategoriId: kopi,
            jatuhTempo: DateTime(2026, 12, 20),
            hariAcuan: 20,
            perulangan: Perulangan.bulanan,
          ),
        );

    // Tujuan (HP sekarang): punya catatan lain yang harus hilang.
    await tujuan
        .into(tujuan.transaksi)
        .insert(
          TransaksiCompanion.insert(
            jenis: JenisTransaksi.pengeluaran,
            nominal: 99,
            kategoriId: 1,
            tanggal: DateTime(2026, 1, 1),
          ),
        );

    await CadanganRepository(tujuan).salinDari(sumber);

    final t = await tujuan.select(tujuan.transaksi).getSingle();
    expect(t.nominal, 18000);
    expect(t.kategoriId, kopi);
    expect((await tujuan.select(tujuan.kategori).get()).map((k) => k.nama), contains('Kopi'));
    expect((await tujuan.select(tujuan.anggaran).getSingle()).nominal, 300000);
    expect((await tujuan.select(tujuan.tagihan).getSingle()).nama, 'Wifi');
  });

  test('backup ke file lalu pulihkan dari file', () async {
    final dir = Directory.systemTemp.createTempSync('cadangan');
    addTearDown(() => dir.deleteSync(recursive: true));
    final asal = AppDatabase.untukTes(NativeDatabase.memory());
    final baru = AppDatabase.untukTes(NativeDatabase.memory());
    addTearDown(asal.close);
    addTearDown(baru.close);
    await asal
        .into(asal.transaksi)
        .insert(
          TransaksiCompanion.insert(
            jenis: JenisTransaksi.pengeluaran,
            nominal: 77000,
            kategoriId: 1,
            tanggal: DateTime(2026, 12, 9),
          ),
        );

    final file = File('${dir.path}/b.sqlite');
    await CadanganRepository(asal).buatBackupKe(file);
    await CadanganRepository(baru).pulihkanDariFile(file);

    expect((await baru.select(baru.transaksi).getSingle()).nominal, 77000);
    expect(file.existsSync(), isFalse);
  });

  test('file yang bukan backup ditolak dan data tidak berubah', () async {
    final dir = Directory.systemTemp.createTempSync('cadangan');
    addTearDown(() => dir.deleteSync(recursive: true));
    final db = AppDatabase.untukTes(NativeDatabase.memory());
    addTearDown(db.close);
    await db
        .into(db.transaksi)
        .insert(
          TransaksiCompanion.insert(
            jenis: JenisTransaksi.pengeluaran,
            nominal: 5000,
            kategoriId: 1,
            tanggal: DateTime(2026, 12, 9),
          ),
        );

    final palsu = File('${dir.path}/foto.sqlite')..writeAsStringSync('bukan database');
    await expectLater(CadanganRepository(db).pulihkanDariFile(palsu), throwsFormatException);

    // Database SQLite kosong juga ditolak.
    final kosong = NativeDatabase(File('${dir.path}/kosong.sqlite'));
    await kosong.ensureOpen(_Pengguna());
    await kosong.runCustom('CREATE TABLE x (a INT)');
    await kosong.close();
    await expectLater(
      CadanganRepository(db).pulihkanDariFile(File('${dir.path}/kosong.sqlite')),
      throwsFormatException,
    );

    expect((await db.select(db.transaksi).getSingle()).nominal, 5000);
  });
}

class _Pengguna extends QueryExecutorUser {
  @override
  int get schemaVersion => 0;
  @override
  Future<void> beforeOpen(QueryExecutor executor, OpeningDetails details) async {}
}
