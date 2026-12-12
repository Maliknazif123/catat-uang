// Data contoh untuk versi demo di browser, supaya pengunjung langsung
// bisa melihat grafik, tagihan, dan anggaran tanpa mengetik dulu.

import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';

Future<void> isiDataContoh(AppDatabase db) async {
  final s = DateTime.now();
  final k = {for (final x in await db.select(db.kategori).get()) '${x.nama}-${x.jenis.name}': x.id};
  DateTime hari(int h) => DateTime(s.year, s.month, h.clamp(1, s.day), 12);
  Future<void> t(String kat, int n, int h, {bool masuk = false, String c = ''}) => db
      .into(db.transaksi)
      .insert(
        TransaksiCompanion.insert(
          jenis: masuk ? JenisTransaksi.pemasukan : JenisTransaksi.pengeluaran,
          nominal: n,
          kategoriId: k['$kat-${masuk ? 'pemasukan' : 'pengeluaran'}']!,
          catatan: Value(c),
          tanggal: hari(h),
        ),
      );
  await db.transaction(() async {
    await t('Gaji', 6500000, 1, masuk: true, c: 'Gaji bulanan');
    await t('Makan', 35000, 1, c: 'Nasi padang');
    await t('Transport', 20000, 2, c: 'Ojek online');
    await t('Belanja', 450000, 3, c: 'Belanja bulanan');
    await t('Makan', 120000, 5);
    await t('Tagihan', 350000, 6, c: 'Listrik');
    await t('Makan', 64000, s.day - 1);
    await t('Transport', 15000, s.day);
    await t('Makan', 28000, s.day, c: 'Kopi susu');
    await db
        .into(db.anggaran)
        .insert(AnggaranCompanion.insert(kategoriId: Value(k['Makan-pengeluaran']!), nominal: 600000));
    await db
        .into(db.anggaran)
        .insert(AnggaranCompanion.insert(kategoriId: Value(k['Belanja-pengeluaran']!), nominal: 1000000));
    await db
        .into(db.tagihan)
        .insert(
          TagihanCompanion.insert(
            nama: 'Cicilan HP',
            nominal: 450000,
            kategoriId: k['Cicilan-pengeluaran']!,
            jatuhTempo: DateTime(s.year, s.month, s.day + 3),
            hariAcuan: (s.day + 3).clamp(1, 28),
            perulangan: Perulangan.bulanan,
            tenorTotal: const Value(6),
            tenorDibayar: const Value(4),
          ),
        );
    await db
        .into(db.tagihan)
        .insert(
          TagihanCompanion.insert(
            nama: 'Internet rumah',
            nominal: 300000,
            kategoriId: k['Tagihan-pengeluaran']!,
            jatuhTempo: DateTime(s.year, s.month, s.day + 10),
            hariAcuan: 20,
            perulangan: Perulangan.bulanan,
          ),
        );
  });
}
