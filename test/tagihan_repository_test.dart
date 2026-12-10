import 'package:catat_uang/core/database/app_database.dart';
import 'package:catat_uang/features/kategori/data/kategori_repository.dart';
import 'package:catat_uang/features/tagihan/data/tagihan_repository.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late TagihanRepository repo;
  late int kategoriCicilan;

  setUp(() async {
    db = AppDatabase.untukTes(NativeDatabase.memory());
    repo = TagihanRepository(db);
    final k = await (db.select(db.kategori)..where((k) => k.ikon.equals('cicilan'))).getSingle();
    kategoriCicilan = k.id;
  });
  tearDown(() => db.close());

  Future<TagihanData> buat({int? tenor, int dibayar = 0, Perulangan p = Perulangan.bulanan}) async {
    final id = await repo.tambah(
      TagihanCompanion.insert(
        nama: 'Cicilan motor',
        nominal: 750000,
        kategoriId: kategoriCicilan,
        jatuhTempo: DateTime(2026, 12, 31),
        hariAcuan: 31,
        perulangan: p,
        tenorTotal: Value(tenor),
        tenorDibayar: Value(dibayar),
      ),
    );
    return (db.select(db.tagihan)..where((t) => t.id.equals(id))).getSingle();
  }

  test('kategori bawaan terisi saat database dibuat', () async {
    final semua = await db.select(db.kategori).get();
    expect(semua.map((k) => k.nama), containsAll(['Makan', 'Transport', 'Belanja', 'Tagihan', 'Cicilan', 'Lainnya']));
  });

  test('sudah bayar: catat pengeluaran, tenor naik, jatuh tempo maju', () async {
    final t = await buat(tenor: 12, dibayar: 3);
    final hasil = await repo.bayar(t, tanggalBayar: DateTime(2026, 12, 30));

    expect(hasil.sesudah.tenorDibayar, 4);
    expect(hasil.sesudah.jatuhTempo, DateTime(2027, 1, 31));
    expect(hasil.sesudah.aktif, isTrue);

    final transaksi = await db.select(db.transaksi).getSingle();
    expect(transaksi.nominal, 750000);
    expect(transaksi.jenis, JenisTransaksi.pengeluaran);
    expect(transaksi.kategoriId, kategoriCicilan);
    expect(transaksi.tagihanId, t.id);
    expect(transaksi.catatan, 'Bayar Cicilan motor (4/12)');
  });

  test('pembayaran terakhir membuat cicilan lunas', () async {
    final t = await buat(tenor: 12, dibayar: 11);
    final hasil = await repo.bayar(t);
    expect(hasil.lunas, isTrue);
    expect(hasil.sesudah.aktif, isFalse);
  });

  test('tagihan sekali selesai setelah dibayar', () async {
    final t = await buat(p: Perulangan.sekali);
    final hasil = await repo.bayar(t);
    expect(hasil.sesudah.aktif, isFalse);
  });

  test('batalkan bayar mengembalikan semuanya', () async {
    final t = await buat(tenor: 12, dibayar: 3);
    final hasil = await repo.bayar(t);
    await repo.batalkanBayar(hasil);

    expect(await db.select(db.transaksi).get(), isEmpty);
    final pulih = await db.select(db.tagihan).getSingle();
    expect(pulih, t);
  });

  test('hapus kategori memindahkan catatan ke Lainnya', () async {
    final kRepo = KategoriRepository(db);
    final id = await kRepo.tambah(nama: 'Kopi', ikon: 'kopi', warna: 0xFF6D4C41, jenis: JenisTransaksi.pengeluaran);
    await db
        .into(db.transaksi)
        .insert(
          TransaksiCompanion.insert(
            jenis: JenisTransaksi.pengeluaran,
            nominal: 20000,
            kategoriId: id,
            tanggal: DateTime(2026, 12, 10),
          ),
        );
    final kopi = await (db.select(db.kategori)..where((k) => k.id.equals(id))).getSingle();
    await kRepo.hapus(kopi);

    final t = await db.select(db.transaksi).getSingle();
    final k = await (db.select(db.kategori)..where((k) => k.id.equals(t.kategoriId))).getSingle();
    expect(k.nama, 'Lainnya');
    expect(k.jenis, JenisTransaksi.pengeluaran);
  });
}
