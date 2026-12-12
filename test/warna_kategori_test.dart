import 'package:catat_uang/core/database/app_database.dart';
import 'package:catat_uang/core/theme/warna_kategori.dart';
import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('warna belum dipakai', () {
    expect(warnaBelumDipakai([warnaKategori[0], warnaKategori[1]]), warnaKategori[2]);
    expect(warnaBelumDipakai(warnaKategori), warnaKategori.first);
  });

  test('kategori buatan sendiri yang warnanya kembar diberi warna lain', () async {
    final db = AppDatabase.untukTes(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    addTearDown(db.close);
    final makan = await (db.select(db.kategori)..where((k) => k.nama.equals('Makan'))).getSingle();
    // Versi lama: kategori baru selalu oranye seperti Makan.
    final id = await db
        .into(db.kategori)
        .insert(
          KategoriCompanion.insert(
            nama: 'Laundry',
            ikon: const Value('pakaian'),
            warna: makan.warna,
            jenis: JenisTransaksi.pengeluaran,
            urutan: const Value(20),
          ),
        );
    await db.perbaikiWarnaKembar();
    final laundry = await (db.select(db.kategori)..where((k) => k.id.equals(id))).getSingle();
    final semua = await (db.select(db.kategori)..where((k) => k.jenis.equalsValue(JenisTransaksi.pengeluaran))).get();
    expect(laundry.warna, isNot(makan.warna));
    expect(semua.map((k) => k.warna).toSet(), hasLength(semua.length), reason: 'tidak ada warna kembar');
    final makanLagi = await (db.select(db.kategori)..where((k) => k.id.equals(makan.id))).getSingle();
    expect(makanLagi.warna, makan.warna, reason: 'kategori bawaan tidak berubah');
  });
}
