import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';

/// Total pemasukan dan pengeluaran dalam satu periode.
class Ringkasan {
  const Ringkasan({this.pemasukan = 0, this.pengeluaran = 0});
  final int pemasukan;
  final int pengeluaran;
  int get saldo => pemasukan - pengeluaran;
}

/// Semua urusan baca/tulis catatan pemasukan & pengeluaran.
class TransaksiRepository {
  TransaksiRepository(this._db);
  final AppDatabase _db;

  /// Awal bulan dan awal bulan berikutnya.
  static (DateTime, DateTime) rentangBulan(DateTime bulan) =>
      (DateTime(bulan.year, bulan.month), DateTime(bulan.year, bulan.month + 1));

  /// Catatan dalam satu bulan, terbaru di atas.
  Stream<List<TransaksiData>> pantauBulan(DateTime bulan) {
    final (awal, akhir) = rentangBulan(bulan);
    return (_db.select(_db.transaksi)
          ..where((t) => t.tanggal.isBiggerOrEqualValue(awal) & t.tanggal.isSmallerThanValue(akhir))
          ..orderBy([(t) => OrderingTerm.desc(t.tanggal), (t) => OrderingTerm.desc(t.id)]))
        .watch();
  }

  /// Tanggal-tanggal yang punya catatan sejak [sejak] (untuk hitung hari beruntun).
  Stream<List<DateTime>> pantauTanggal({required DateTime sejak}) {
    final q = _db.selectOnly(_db.transaksi, distinct: true)
      ..addColumns([_db.transaksi.tanggal])
      ..where(_db.transaksi.tanggal.isBiggerOrEqualValue(sejak));
    return q.watch().map((baris) => [for (final b in baris) b.read(_db.transaksi.tanggal)!]);
  }

  /// Mencari catatan berdasarkan isi catatan atau nama kategori.
  /// Contoh: "bensin" menemukan catatan "isi bensin" dan kategori "Bensin".
  Stream<List<TransaksiData>> cari(String kata) {
    final k = kata.trim();
    if (k.isEmpty) return Stream.value(const []);
    final pola = '%${k.replaceAll('%', r'\%').replaceAll('_', r'\_')}%';
    final kategoriCocok = _db.selectOnly(_db.kategori)
      ..addColumns([_db.kategori.id])
      ..where(_db.kategori.nama.like(pola, escapeChar: r'\'));
    return (_db.select(_db.transaksi)
          ..where((t) => t.catatan.like(pola, escapeChar: r'\') | t.kategoriId.isInQuery(kategoriCocok))
          ..orderBy([(t) => OrderingTerm.desc(t.tanggal), (t) => OrderingTerm.desc(t.id)])
          ..limit(300))
        .watch();
  }

  Future<int> tambah({
    required JenisTransaksi jenis,
    required int nominal,
    required int kategoriId,
    String catatan = '',
    required DateTime tanggal,
    int? tagihanId,
  }) {
    return _db
        .into(_db.transaksi)
        .insert(
          TransaksiCompanion.insert(
            jenis: jenis,
            nominal: nominal,
            kategoriId: kategoriId,
            catatan: Value(catatan.trim()),
            tanggal: tanggal,
            tagihanId: Value(tagihanId),
          ),
        );
  }

  Future<void> ubah(TransaksiData t) => _db.update(_db.transaksi).replace(t);

  Future<void> hapus(int id) => (_db.delete(_db.transaksi)..where((t) => t.id.equals(id))).go();

  /// Mengembalikan catatan yang baru dihapus (untuk tombol "Batalkan").
  Future<void> kembalikan(TransaksiData t) => _db.into(_db.transaksi).insert(t, mode: InsertMode.insertOrReplace);
}

/// Menghitung ringkasan dari daftar catatan.
Ringkasan hitungRingkasan(Iterable<TransaksiData> daftar) {
  var masuk = 0, keluar = 0;
  for (final t in daftar) {
    if (t.jenis == JenisTransaksi.pemasukan) {
      masuk += t.nominal;
    } else {
      keluar += t.nominal;
    }
  }
  return Ringkasan(pemasukan: masuk, pengeluaran: keluar);
}

final transaksiRepositoryProvider = Provider((ref) => TransaksiRepository(ref.watch(databaseProvider)));

/// Catatan per bulan. Contoh: ref.watch(transaksiBulanProvider(DateTime(2026, 12)))
final transaksiBulanProvider = StreamProvider.family<List<TransaksiData>, DateTime>(
  (ref, bulan) => ref.watch(transaksiRepositoryProvider).pantauBulan(bulan),
);

/// Jumlah hari berturut-turut pengguna mencatat (lihat hariBeruntun).
final tanggalTercatatProvider = StreamProvider<List<DateTime>>((ref) {
  final s = DateTime.now();
  return ref.watch(transaksiRepositoryProvider).pantauTanggal(sejak: DateTime(s.year - 1, s.month, s.day));
});
