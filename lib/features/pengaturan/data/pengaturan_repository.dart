import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';

/// Menyimpan pengaturan kecil seperti tema dan kategori terakhir dipakai.
class PengaturanRepository {
  PengaturanRepository(this._db);
  final AppDatabase _db;

  static const kunciTema = 'tema';
  static const kunciWarna = 'tema_warna';
  static const kunciPengingat = 'pengingat_aktif';
  static const kunciSembunyikanSaldo = 'sembunyikan_saldo';
  static const kunciRingkasanDitutup = 'ringkasan_ditutup';
  static const kunciLatarCuaca = 'latar_cuaca';
  static const kunciSudahKenalan = 'sudah_kenalan';
  static const kunciCuacaTerakhir = 'cuaca_terakhir';
  static String kunciKategoriTerakhir(JenisTransaksi j) => 'kategori_terakhir_${j.name}';

  Stream<String?> pantau(String kunci) =>
      (_db.select(_db.pengaturan)..where((p) => p.kunci.equals(kunci))).watchSingleOrNull().map((p) => p?.nilai);

  Future<String?> baca(String kunci) async =>
      (await (_db.select(_db.pengaturan)..where((p) => p.kunci.equals(kunci))).getSingleOrNull())?.nilai;

  Future<void> simpan(String kunci, String nilai) =>
      _db.into(_db.pengaturan).insertOnConflictUpdate(PengaturanCompanion.insert(kunci: kunci, nilai: nilai));
}

final pengaturanRepositoryProvider = Provider((ref) => PengaturanRepository(ref.watch(databaseProvider)));

/// Mode tema: ikuti sistem, terang, atau gelap.
final modeTemaProvider = StreamProvider<ThemeMode>(
  (ref) => ref
      .watch(pengaturanRepositoryProvider)
      .pantau(PengaturanRepository.kunciTema)
      .map((nilai) => ThemeMode.values.firstWhere((m) => m.name == nilai, orElse: () => ThemeMode.system)),
);

/// Apakah pengingat tagihan dinyalakan (bawaan: nyala).
final pengingatAktifProvider = StreamProvider<bool>(
  (ref) => ref
      .watch(pengaturanRepositoryProvider)
      .pantau(PengaturanRepository.kunciPengingat)
      .map((nilai) => nilai != 'false'),
);

/// Apakah nominal di kartu saldo disembunyikan (ikon mata).
final sembunyikanSaldoProvider = StreamProvider<bool>(
  (ref) => ref
      .watch(pengaturanRepositoryProvider)
      .pantau(PengaturanRepository.kunciSembunyikanSaldo)
      .map((nilai) => nilai == 'true'),
);

/// Bulan ringkasan yang sudah ditutup pengguna (format 2026-11).
final ringkasanDitutupProvider = StreamProvider<String?>(
  (ref) => ref.watch(pengaturanRepositoryProvider).pantau(PengaturanRepository.kunciRingkasanDitutup),
);

/// Tema warna pilihan pengguna (bawaan: Mint).
final temaWarnaProvider = StreamProvider<TemaWarna>(
  (ref) => ref.watch(pengaturanRepositoryProvider).pantau(PengaturanRepository.kunciWarna).map(TemaWarna.dariNama),
);

/// Latar beranda ikut cuaca (bawaan: mati, karena butuh izin lokasi).
final latarCuacaAktifProvider = StreamProvider<bool>(
  (ref) => ref.watch(pengaturanRepositoryProvider).pantau(PengaturanRepository.kunciLatarCuaca).map((v) => v == 'true'),
);

/// Sudah melewati layar perkenalan? (null = masih memuat)
final sudahKenalanProvider = StreamProvider<bool>(
  (ref) =>
      ref.watch(pengaturanRepositoryProvider).pantau(PengaturanRepository.kunciSudahKenalan).map((v) => v == 'true'),
);
