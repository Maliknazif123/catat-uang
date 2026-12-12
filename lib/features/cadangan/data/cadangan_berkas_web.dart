// Versi web (demo di browser): backup berbentuk file belum didukung.

import 'dart:typed_data';

import '../../../core/database/app_database.dart';
import 'cadangan_repository.dart';

Future<Uint8List> buatBackup(AppDatabase db) => throw UnsupportedError('Backup hanya tersedia di aplikasi Android');

Future<void> pulihkan(CadanganRepository repo, Uint8List isi) =>
    throw UnsupportedError('Pulihkan hanya tersedia di aplikasi Android');
