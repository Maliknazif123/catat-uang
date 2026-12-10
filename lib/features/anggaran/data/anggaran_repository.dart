import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../../kategori/data/kategori_repository.dart';
import '../../transaksi/data/transaksi_repository.dart';

/// Kondisi anggaran: aman (< 80%), hampir habis (80-99%), atau terlampaui.
enum LevelAnggaran { aman, hampirHabis, terlampaui }

/// Batas persen untuk peringatan "hampir habis".
const batasHampirHabis = 0.8;

class StatusAnggaran {
  const StatusAnggaran({required this.kategori, required this.batas, required this.terpakai});
  final KategoriData kategori;
  final int batas;
  final int terpakai;

  int get sisa => batas - terpakai;
  double get persen => batas <= 0 ? 0 : terpakai / batas;

  LevelAnggaran get level {
    if (persen >= 1) return LevelAnggaran.terlampaui;
    if (persen >= batasHampirHabis) return LevelAnggaran.hampirHabis;
    return LevelAnggaran.aman;
  }
}

class AnggaranRepository {
  AnggaranRepository(this._db);
  final AppDatabase _db;

  /// Peta kategoriId -> batas per bulan.
  Stream<Map<int, int>> pantauSemua() =>
      _db.select(_db.anggaran).watch().map((daftar) => {for (final a in daftar) a.kategoriId: a.nominal});

  Future<void> simpan(int kategoriId, int nominal) => _db
      .into(_db.anggaran)
      .insertOnConflictUpdate(AnggaranCompanion.insert(kategoriId: Value(kategoriId), nominal: nominal));

  Future<void> hapus(int kategoriId) => (_db.delete(_db.anggaran)..where((a) => a.kategoriId.equals(kategoriId))).go();

  /// Status anggaran satu kategori di bulan [bulan]. Null kalau tidak ada anggaran.
  Future<StatusAnggaran?> statusKategori(int kategoriId, DateTime bulan) async {
    final a = await (_db.select(_db.anggaran)..where((x) => x.kategoriId.equals(kategoriId))).getSingleOrNull();
    if (a == null) return null;
    final k = await (_db.select(_db.kategori)..where((x) => x.id.equals(kategoriId))).getSingle();
    final (awal, akhir) = TransaksiRepository.rentangBulan(bulan);
    final jumlah = _db.transaksi.nominal.sum();
    final terpakai =
        await (_db.selectOnly(_db.transaksi)
              ..addColumns([jumlah])
              ..where(
                _db.transaksi.kategoriId.equals(kategoriId) &
                    _db.transaksi.jenis.equalsValue(JenisTransaksi.pengeluaran) &
                    _db.transaksi.tanggal.isBiggerOrEqualValue(awal) &
                    _db.transaksi.tanggal.isSmallerThanValue(akhir),
              ))
            .map((r) => r.read(jumlah))
            .getSingle();
    return StatusAnggaran(kategori: k, batas: a.nominal, terpakai: terpakai ?? 0);
  }
}

/// Menghitung status semua anggaran dari data yang sudah ada.
List<StatusAnggaran> hitungStatusAnggaran({
  required Map<int, int> anggaran,
  required Iterable<TransaksiData> transaksiBulanIni,
  required Map<int, KategoriData> kategori,
}) {
  final terpakai = <int, int>{};
  for (final t in transaksiBulanIni) {
    if (t.jenis != JenisTransaksi.pengeluaran) continue;
    terpakai[t.kategoriId] = (terpakai[t.kategoriId] ?? 0) + t.nominal;
  }
  final hasil = [
    for (final e in anggaran.entries)
      if (kategori[e.key] != null)
        StatusAnggaran(kategori: kategori[e.key]!, batas: e.value, terpakai: terpakai[e.key] ?? 0),
  ]..sort((a, b) => b.persen.compareTo(a.persen));
  return hasil;
}

final anggaranRepositoryProvider = Provider((ref) => AnggaranRepository(ref.watch(databaseProvider)));

final semuaAnggaranProvider = StreamProvider<Map<int, int>>(
  (ref) => ref.watch(anggaranRepositoryProvider).pantauSemua(),
);

DateTime bulanIni() {
  final s = DateTime.now();
  return DateTime(s.year, s.month);
}

/// Status anggaran bulan ini, urut dari yang paling banyak terpakai.
final statusAnggaranProvider = Provider<List<StatusAnggaran>>((ref) {
  return hitungStatusAnggaran(
    anggaran: ref.watch(semuaAnggaranProvider).value ?? const {},
    transaksiBulanIni: ref.watch(transaksiBulanProvider(bulanIni())).value ?? const [],
    kategori: ref.watch(petaKategoriProvider),
  );
});
