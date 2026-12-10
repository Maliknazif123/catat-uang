import 'package:catat_uang/core/database/app_database.dart';
import 'package:catat_uang/features/transaksi/data/transaksi_repository.dart';
import 'package:catat_uang/features/transaksi/ui/form_transaksi_sheet.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('cari berdasarkan catatan dan nama kategori, tanpa beda huruf besar/kecil', () async {
    final db = AppDatabase.untukTes(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = TransaksiRepository(db);
    final transport = await (db.select(db.kategori)..where((k) => k.nama.equals('Transport'))).getSingle();
    final makan = await (db.select(db.kategori)..where((k) => k.nama.equals('Makan'))).getSingle();
    Future<void> catat(int n, int k, String c) => repo.tambah(
      jenis: JenisTransaksi.pengeluaran,
      nominal: n,
      kategoriId: k,
      catatan: c,
      tanggal: DateTime(2026, 12, 1),
    );
    await catat(30000, transport.id, 'Isi BENSIN');
    await catat(20000, makan.id, 'Kopi susu');
    await catat(15000, makan.id, '100% enak');

    Future<List<int>> cari(String q) async => (await repo.cari(q).first).map((t) => t.nominal).toList();
    expect(await cari('bensin'), [30000]);
    expect(await cari('transport'), [30000]);
    expect(await cari('makan'), unorderedEquals([20000, 15000]));
    expect(await cari('%'), [15000]);
    expect(await cari('   '), isEmpty);
  });

  test('label nominal cepat', () {
    expect(nominalCepat.map(labelNominalCepat), ['5rb', '10rb', '20rb', '50rb', '100rb']);
  });
}
