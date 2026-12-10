// Definisi tabel database.
//
// Drift membaca kelas-kelas di bawah ini lalu otomatis membuat kode
// (file app_database.g.dart) untuk menyimpan dan membaca data.
// Setiap kelas = satu tabel, setiap getter = satu kolom.

import 'package:drift/drift.dart';

/// Jenis transaksi: uang keluar atau uang masuk.
enum JenisTransaksi { pengeluaran, pemasukan }

/// Seberapa sering tagihan berulang.
enum Perulangan { bulanan, mingguan, sekali }

/// Kategori, misalnya Makan atau Transport.
class Kategori extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nama => text().withLength(min: 1, max: 40)();

  /// Kunci ikon (lihat core/widgets/ikon_kategori.dart).
  TextColumn get ikon => text().withDefault(const Constant('lainnya'))();

  /// Warna dalam format angka ARGB, misalnya 0xFF4CAF50.
  IntColumn get warna => integer()();

  /// Kategori untuk pengeluaran atau pemasukan.
  IntColumn get jenis => intEnum<JenisTransaksi>()();

  /// true untuk kategori bawaan aplikasi (tidak bisa dihapus).
  BoolColumn get bawaan => boolean().withDefault(const Constant(false))();
  IntColumn get urutan => integer().withDefault(const Constant(0))();
}

/// Satu catatan pemasukan atau pengeluaran.
class Transaksi extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get jenis => intEnum<JenisTransaksi>()();

  /// Nominal dalam Rupiah (bilangan bulat, tanpa sen).
  IntColumn get nominal => integer()();
  IntColumn get kategoriId => integer().references(Kategori, #id)();
  TextColumn get catatan => text().withDefault(const Constant(''))();
  DateTimeColumn get tanggal => dateTime()();

  /// Diisi kalau transaksi ini dibuat dari tombol "Sudah bayar".
  IntColumn get tagihanId => integer().nullable()();
  DateTimeColumn get dibuatPada =>
      dateTime().withDefault(currentDateAndTime)();
}

/// Tagihan rutin atau cicilan.
class Tagihan extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nama => text().withLength(min: 1, max: 60)();
  IntColumn get nominal => integer()();
  IntColumn get kategoriId => integer().references(Kategori, #id)();

  /// Tanggal jatuh tempo berikutnya.
  DateTimeColumn get jatuhTempo => dateTime()();

  /// Tanggal asli jatuh tempo (1-31). Dipakai supaya tagihan tanggal 31
  /// tetap kembali ke tanggal 31 setelah melewati bulan pendek.
  IntColumn get hariAcuan => integer()();
  IntColumn get perulangan => intEnum<Perulangan>()();

  /// Khusus cicilan: jumlah total kali bayar (misal 12). Null = bukan cicilan.
  IntColumn get tenorTotal => integer().nullable()();

  /// Khusus cicilan: sudah dibayar berapa kali.
  IntColumn get tenorDibayar => integer().withDefault(const Constant(0))();

  /// false kalau sudah lunas / selesai.
  BoolColumn get aktif => boolean().withDefault(const Constant(true))();
  TextColumn get catatan => text().withDefault(const Constant(''))();
}

/// Pengaturan sederhana berbentuk kunci-nilai (misalnya tema).
class Pengaturan extends Table {
  TextColumn get kunci => text()();
  TextColumn get nilai => text()();

  @override
  Set<Column> get primaryKey => {kunci};
}

/// Batas belanja bulanan per kategori pengeluaran.
/// Berlaku sama setiap bulan sampai diubah.
class Anggaran extends Table {
  IntColumn get kategoriId => integer().references(Kategori, #id, onDelete: KeyAction.cascade)();

  /// Batas per bulan dalam Rupiah.
  IntColumn get nominal => integer()();

  @override
  Set<Column> get primaryKey => {kategoriId};
}
