import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../domain/jadwal.dart';

/// Hasil menekan "Sudah bayar". Disimpan supaya bisa dibatalkan.
class HasilBayar {
  const HasilBayar({required this.sebelum, required this.sesudah, required this.transaksiId});
  final TagihanData sebelum;
  final TagihanData sesudah;
  final int transaksiId;

  /// true kalau tagihan/cicilan selesai (lunas) setelah pembayaran ini.
  bool get lunas => sebelum.aktif && !sesudah.aktif;
}

class TagihanRepository {
  TagihanRepository(this._db);
  final AppDatabase _db;

  Stream<List<TagihanData>> pantau({required bool aktif}) => (_db.select(_db.tagihan)
        ..where((t) => t.aktif.equals(aktif))
        ..orderBy([(t) => OrderingTerm(expression: t.jatuhTempo), (t) => OrderingTerm(expression: t.id)]))
      .watch();

  Future<List<TagihanData>> semuaAktif() =>
      (_db.select(_db.tagihan)..where((t) => t.aktif.equals(true))).get();

  Future<int> tambah(TagihanCompanion data) => _db.into(_db.tagihan).insert(data);

  Future<void> ubah(TagihanData t) => _db.update(_db.tagihan).replace(t);

  Future<void> hapus(int id) => (_db.delete(_db.tagihan)..where((t) => t.id.equals(id))).go();

  Future<void> kembalikan(TagihanData t) =>
      _db.into(_db.tagihan).insert(t, mode: InsertMode.insertOrReplace);

  /// Tombol "Sudah bayar":
  /// 1. Mencatat pengeluaran sebesar nominal tagihan.
  /// 2. Kalau cicilan, menambah jumlah yang sudah dibayar (misal 3/12 -> 4/12).
  /// 3. Memajukan jatuh tempo ke periode berikutnya, atau menandai selesai.
  Future<HasilBayar> bayar(TagihanData t, {DateTime? tanggalBayar}) {
    return _db.transaction(() async {
      final transaksiId = await _db.into(_db.transaksi).insert(TransaksiCompanion.insert(
            jenis: JenisTransaksi.pengeluaran,
            nominal: t.nominal,
            kategoriId: t.kategoriId,
            catatan: Value(_catatanBayar(t)),
            tanggal: tanggalBayar ?? DateTime.now(),
            tagihanId: Value(t.id),
          ));

      final dibayar = t.tenorTotal == null ? t.tenorDibayar : t.tenorDibayar + 1;
      final tenorHabis = t.tenorTotal != null && dibayar >= t.tenorTotal!;
      final berikut = jatuhTempoBerikutnya(
        jatuhTempo: t.jatuhTempo,
        perulangan: t.perulangan,
        hariAcuan: t.hariAcuan,
      );
      final selesai = tenorHabis || berikut == null;

      final sesudah = t.copyWith(
        tenorDibayar: dibayar,
        jatuhTempo: selesai ? t.jatuhTempo : berikut,
        aktif: !selesai,
      );
      await _db.update(_db.tagihan).replace(sesudah);
      return HasilBayar(sebelum: t, sesudah: sesudah, transaksiId: transaksiId);
    });
  }

  /// Membatalkan "Sudah bayar": hapus catatan pengeluaran & pulihkan tagihan.
  Future<void> batalkanBayar(HasilBayar hasil) {
    return _db.transaction(() async {
      await (_db.delete(_db.transaksi)..where((x) => x.id.equals(hasil.transaksiId))).go();
      await _db.update(_db.tagihan).replace(hasil.sebelum);
    });
  }

  static String _catatanBayar(TagihanData t) {
    if (t.tenorTotal != null) {
      return 'Bayar ${t.nama} (${t.tenorDibayar + 1}/${t.tenorTotal})';
    }
    return 'Bayar ${t.nama}';
  }
}

final tagihanRepositoryProvider =
    Provider((ref) => TagihanRepository(ref.watch(databaseProvider)));

final tagihanAktifProvider = StreamProvider<List<TagihanData>>(
    (ref) => ref.watch(tagihanRepositoryProvider).pantau(aktif: true));

final tagihanSelesaiProvider = StreamProvider<List<TagihanData>>(
    (ref) => ref.watch(tagihanRepositoryProvider).pantau(aktif: false));
