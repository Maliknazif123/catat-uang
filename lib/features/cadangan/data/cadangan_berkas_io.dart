// Backup & restore memakai file (khusus Android/desktop, bukan web).

import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/database/app_database.dart';
import 'cadangan_repository.dart';

Future<Uint8List> buatBackup(AppDatabase db) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/backup-sementara.sqlite');
  await backupKeFile(db, file);
  final isi = await file.readAsBytes();
  file.deleteSync();
  return isi;
}

/// Menulis salinan database ke [file].
Future<void> backupKeFile(AppDatabase db, File file) async {
  if (file.existsSync()) file.deleteSync();
  final jalur = file.path.replaceAll("'", "''");
  await db.customStatement("VACUUM INTO '$jalur'");
}

Future<void> pulihkan(CadanganRepository repo, Uint8List isi) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/pulihkan-sementara.sqlite');
  await file.writeAsBytes(isi, flush: true);
  await pulihkanDariBerkas(repo, file);
}

/// Memulihkan dari file backup di [file]. File dihapus setelah selesai.
Future<void> pulihkanDariBerkas(CadanganRepository repo, File file) async {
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
    await repo.salinDari(sumber);
  } on FormatException {
    rethrow;
  } catch (_) {
    throw const FormatException('File ini bukan backup Catat Uang');
  } finally {
    await sumber.close();
    if (file.existsSync()) file.deleteSync();
  }
}

/// Dipakai tes: backup/pulihkan langsung lewat file.
extension CadanganBerkas on CadanganRepository {
  Future<void> buatBackupKe(File file) => backupKeFile(db, file);
  Future<void> pulihkanDariFile(File file) => pulihkanDariBerkas(this, file);
}
