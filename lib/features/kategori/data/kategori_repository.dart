import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';

/// Semua urusan baca/tulis kategori ada di sini.
class KategoriRepository {
  KategoriRepository(this._db);
  final AppDatabase _db;

  Stream<List<KategoriData>> pantauSemua() => (_db.select(
    _db.kategori,
  )..orderBy([(k) => OrderingTerm(expression: k.urutan), (k) => OrderingTerm(expression: k.id)])).watch();

  Future<int> tambah({
    required String nama,
    required String ikon,
    required int warna,
    required JenisTransaksi jenis,
  }) async {
    final urutanTerakhir = _db.kategori.urutan.max();
    final maks = await (_db.selectOnly(
      _db.kategori,
    )..addColumns([urutanTerakhir])).map((r) => r.read(urutanTerakhir)).getSingle();
    return _db
        .into(_db.kategori)
        .insert(
          KategoriCompanion.insert(
            nama: nama.trim(),
            ikon: Value(ikon),
            warna: warna,
            jenis: jenis,
            urutan: Value((maks ?? 0) + 1),
          ),
        );
  }

  Future<void> ubah(KategoriData k) => _db.update(_db.kategori).replace(k);

  /// Menghapus kategori buatan sendiri. Catatan dan tagihan yang memakai
  /// kategori ini dipindahkan ke kategori "Lainnya" dengan jenis yang sama.
  Future<void> hapus(KategoriData k) async {
    if (k.bawaan) {
      throw StateError('Kategori bawaan tidak bisa dihapus');
    }
    await _db.transaction(() async {
      final lainnya =
          await (_db.select(_db.kategori)
                ..where((x) => x.bawaan.equals(true) & x.ikon.equals('lainnya') & x.jenis.equalsValue(k.jenis))
                ..limit(1))
              .getSingle();
      await (_db.update(
        _db.transaksi,
      )..where((t) => t.kategoriId.equals(k.id))).write(TransaksiCompanion(kategoriId: Value(lainnya.id)));
      await (_db.update(
        _db.tagihan,
      )..where((t) => t.kategoriId.equals(k.id))).write(TagihanCompanion(kategoriId: Value(lainnya.id)));
      await (_db.delete(_db.kategori)..where((x) => x.id.equals(k.id))).go();
    });
  }
}

final kategoriRepositoryProvider = Provider((ref) => KategoriRepository(ref.watch(databaseProvider)));

/// Daftar semua kategori, otomatis diperbarui saat ada perubahan.
final semuaKategoriProvider = StreamProvider<List<KategoriData>>(
  (ref) => ref.watch(kategoriRepositoryProvider).pantauSemua(),
);

/// Kategori berdasarkan id, untuk mencari dengan cepat.
final petaKategoriProvider = Provider<Map<int, KategoriData>>((ref) {
  final daftar = ref.watch(semuaKategoriProvider).value ?? const [];
  return {for (final k in daftar) k.id: k};
});
