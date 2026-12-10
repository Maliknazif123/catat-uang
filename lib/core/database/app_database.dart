// Pintu masuk database aplikasi.
//
// Setelah mengubah tables.dart, jalankan perintah ini untuk membuat ulang
// file app_database.g.dart:
//   dart run build_runner build

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

export 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Kategori, Transaksi, Tagihan, Pengaturan, Anggaran])
class AppDatabase extends _$AppDatabase {
  /// Database sungguhan, disimpan di memori HP sebagai file catat_uang.sqlite.
  AppDatabase() : super(driftDatabase(name: namaFile));

  /// Untuk tes: database sementara di memori.
  AppDatabase.untukTes(super.executor);

  static const namaFile = 'catat_uang';

  /// Naikkan angka ini setiap kali struktur tabel berubah, lalu tambahkan
  /// langkah perpindahan di [migration].
  @override
  ///
  /// Riwayat versi:
  /// 1 = awal (kategori, transaksi, tagihan, pengaturan)
  /// 2 = tambah tabel anggaran
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _isiKategoriBawaan();
        },
        onUpgrade: (m, dari, ke) async {
          if (dari < 2) await m.createTable(anggaran);
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Future<void> _isiKategoriBawaan() async {
    const keluar = JenisTransaksi.pengeluaran;
    const masuk = JenisTransaksi.pemasukan;
    final daftar = [
      ('Makan', 'makan', 0xFFEF6C00, keluar),
      ('Transport', 'transport', 0xFF1E88E5, keluar),
      ('Belanja', 'belanja', 0xFF8E24AA, keluar),
      ('Tagihan', 'tagihan', 0xFFE53935, keluar),
      ('Cicilan', 'cicilan', 0xFF6D4C41, keluar),
      ('Lainnya', 'lainnya', 0xFF757575, keluar),
      ('Gaji', 'gaji', 0xFF2E7D32, masuk),
      ('Bonus', 'bonus', 0xFF00897B, masuk),
      ('Lainnya', 'lainnya', 0xFF757575, masuk),
    ];
    await batch((b) {
      for (var i = 0; i < daftar.length; i++) {
        final (nama, ikon, warna, jenis) = daftar[i];
        b.insert(
          kategori,
          KategoriCompanion.insert(
            nama: nama,
            ikon: Value(ikon),
            warna: warna,
            jenis: jenis,
            bawaan: const Value(true),
            urutan: Value(i),
          ),
        );
      }
    });
  }
}
