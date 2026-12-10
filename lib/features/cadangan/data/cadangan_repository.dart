// Ekspor CSV serta backup & restore seluruh data.
//
// - CSV: bisa dibuka di Excel / Google Sheets.
// - Backup: salinan utuh database (.sqlite). Simpan di Google Drive atau
//   kirim ke diri sendiri supaya data aman kalau HP rusak/ganti.

import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';

class CadanganRepository {
  CadanganRepository(this._db);
  final AppDatabase _db;

  static String _stempel(DateTime t) => DateFormat('yyyyMMdd-HHmm').format(t);
  static String namaFileCsv(DateTime t) => 'catat-uang-${_stempel(t)}.csv';
  static String namaFileBackup(DateTime t) => 'catat-uang-backup-${_stempel(t)}.sqlite';

  /// Isi file CSV untuk semua catatan (siap disimpan).
  Future<Uint8List> eksporCsv() async {
    final transaksi = await (_db.select(_db.transaksi)..orderBy([(t) => OrderingTerm(expression: t.tanggal)])).get();
    final kategori = {for (final k in await _db.select(_db.kategori).get()) k.id: k.nama};
    // BOM di depan supaya Excel membaca huruf dengan benar.
    return Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode(buatCsv(transaksi, kategori))]);
  }

  /// Membuat salinan database yang utuh dan konsisten.
  Future<Uint8List> buatBackup() async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/backup-sementara.sqlite');
    await buatBackupKe(file);
    final isi = await file.readAsBytes();
    file.deleteSync();
    return isi;
  }

  /// Menulis salinan database ke [file].
  Future<void> buatBackupKe(File file) async {
    if (file.existsSync()) file.deleteSync();
    final jalur = file.path.replaceAll("'", "''");
    await _db.customStatement("VACUUM INTO '$jalur'");
  }

  /// Memulihkan dari isi file backup. Data sekarang akan DIGANTI.
  /// Melempar [FormatException] kalau file bukan backup Catat Uang.
  Future<void> pulihkan(Uint8List isi) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/pulihkan-sementara.sqlite');
    await file.writeAsBytes(isi, flush: true);
    await pulihkanDariFile(file);
  }

  /// Memulihkan dari file backup di [file]. File dihapus setelah selesai.
  Future<void> pulihkanDariFile(File file) async {
    final sumber = AppDatabase.untukTes(
      NativeDatabase(
        file,
        // Diperiksa sebelum database dibuka: file harus database Catat Uang
        // (punya nomor versi). Tanpa ini, file SQLite lain akan dianggap
        // database baru yang kosong.
        setup: (mentah) {
          final versi = mentah.select('PRAGMA user_version').first.values.first as int;
          final adaKategori = mentah
              .select("SELECT name FROM sqlite_master WHERE type='table' AND name='kategori'")
              .isNotEmpty;
          if (versi == 0 || !adaKategori) {
            throw const FormatException('File ini bukan backup Catat Uang');
          }
        },
      ),
    );
    try {
      await salinDari(sumber);
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('File ini bukan backup Catat Uang');
    } finally {
      await sumber.close();
      if (file.existsSync()) file.deleteSync();
    }
  }

  /// Mengganti seluruh isi database dengan isi database [sumber].
  Future<void> salinDari(AppDatabase sumber) async {
    late final List<KategoriData> kategori;
    late final List<TransaksiData> transaksi;
    late final List<TagihanData> tagihan;
    late final List<AnggaranData> anggaran;
    late final List<PengaturanData> pengaturan;
    try {
      kategori = await sumber.select(sumber.kategori).get();
      transaksi = await sumber.select(sumber.transaksi).get();
      tagihan = await sumber.select(sumber.tagihan).get();
      anggaran = await sumber.select(sumber.anggaran).get();
      pengaturan = await sumber.select(sumber.pengaturan).get();
    } catch (_) {
      throw const FormatException('File ini bukan backup Catat Uang');
    }
    if (kategori.isEmpty) {
      throw const FormatException('File backup kosong atau rusak');
    }

    await _db.transaction(() async {
      // Hapus dari tabel "anak" dulu, baru tabel induknya.
      await _db.delete(_db.anggaran).go();
      await _db.delete(_db.transaksi).go();
      await _db.delete(_db.tagihan).go();
      await _db.delete(_db.pengaturan).go();
      await _db.delete(_db.kategori).go();
      await _db.batch((b) {
        b.insertAll(_db.kategori, kategori);
        b.insertAll(_db.transaksi, transaksi);
        b.insertAll(_db.tagihan, tagihan);
        b.insertAll(_db.anggaran, anggaran);
        b.insertAll(_db.pengaturan, pengaturan);
      });
    });
  }
}

/// Mengubah daftar catatan menjadi teks CSV.
/// Pemisah titik koma (;) karena Excel berbahasa Indonesia memakainya.
String buatCsv(List<TransaksiData> transaksi, Map<int, String> namaKategori) {
  String sel(String s) {
    if (s.contains(RegExp(r'[;"\n\r]'))) return '"${s.replaceAll('"', '""')}"';
    return s;
  }

  final f = DateFormat('yyyy-MM-dd');
  final baris = <String>['Tanggal;Jenis;Kategori;Nominal;Catatan'];
  for (final t in transaksi) {
    baris.add(
      [
        f.format(t.tanggal),
        t.jenis == JenisTransaksi.pemasukan ? 'Pemasukan' : 'Pengeluaran',
        sel(namaKategori[t.kategoriId] ?? ''),
        '${t.nominal}',
        sel(t.catatan),
      ].join(';'),
    );
  }
  return '${baris.join('\r\n')}\r\n';
}

final cadanganRepositoryProvider = Provider((ref) => CadanganRepository(ref.watch(databaseProvider)));
