// Tes alur input cepat: tombol + -> ketik nominal -> pilih kategori -> Simpan.

import 'package:catat_uang/app.dart';
import 'package:catat_uang/core/database/app_database.dart';
import 'package:catat_uang/core/providers.dart';
import 'package:catat_uang/features/pengingat/data/pengingat_service.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

/// Lewati layar perkenalan.
Future<void> sudahKenalan(AppDatabase db) =>
    db.into(db.pengaturan).insert(PengaturanCompanion.insert(kunci: 'sudah_kenalan', nilai: 'true'));

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  testWidgets('mencatat pengeluaran dalam 3 ketukan', (tester) async {
    final db = AppDatabase.untukTes(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    addTearDown(db.close);

    await tester.runAsync(() async {
      await sudahKenalan(db);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            pengingatServiceProvider.overrideWithValue(PengingatPalsu()),
            animasiLatarProvider.overrideWithValue(false),
          ],
          child: const CatatUangApp(),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();

    // Ketukan 1: tombol +
    await tester.tap(find.byTooltip('Tambah catatan').first);
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('input-nominal')), '5000');
    expect(find.text('5.000'), findsOneWidget);
    // Tombol nominal cepat menambah: 5.000 + 20.000 = 25.000
    await tester.tap(find.text('+20rb'));
    await tester.pump();
    expect(find.text('25.000'), findsOneWidget);

    // Ketukan 2: kategori Makan
    await tester.tap(find.byKey(const ValueKey('kategori-Makan')));
    await tester.pump();

    // Ketukan 3: Simpan
    await tester.ensureVisible(find.text('Simpan'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Simpan'));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();

    final semua = await tester.runAsync(() => db.select(db.transaksi).get());
    expect(semua, hasLength(1));
    expect(semua!.single.nominal, 25000);
    expect(semua.single.jenis, JenisTransaksi.pengeluaran);

    // Beranda langsung menampilkan pengeluaran baru.
    expect(find.text('Rp25.000'), findsWidgets);

    await tester.pumpWidget(const SizedBox());
    // Beri waktu query database yang masih berjalan untuk selesai sebelum ditutup.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
  });

  testWidgets('menghapus catatan dari layar ubah', (tester) async {
    final db = AppDatabase.untukTes(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    addTearDown(db.close);
    await tester.runAsync(() async {
      await db
          .into(db.transaksi)
          .insert(
            TransaksiCompanion.insert(
              jenis: JenisTransaksi.pengeluaran,
              nominal: 15000,
              kategoriId: 1,
              tanggal: DateTime.now(),
            ),
          );
      await sudahKenalan(db);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            pengingatServiceProvider.overrideWithValue(PengingatPalsu()),
            animasiLatarProvider.overrideWithValue(false),
          ],
          child: const CatatUangApp(),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();

    await tester.tap(find.text('Catatan').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, '-Rp15.000'));
    await tester.pumpAndSettle();
    expect(find.text('Ubah catatan'), findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(find.text('Hapus'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    final semua = await tester.runAsync(() => db.select(db.transaksi).get());
    expect(semua, isEmpty);
    expect(find.text('Catatan dihapus'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('dibuka dari widget "+ Catat" langsung menampilkan lembar catatan', (tester) async {
    const saluran = MethodChannel('catat_uang/aksi');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(saluran, (call) async {
      return call.method == 'ambilAksiAwal' ? 'catat' : null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(saluran, null));
    final db = AppDatabase.untukTes(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    addTearDown(db.close);
    await tester.runAsync(() async {
      await sudahKenalan(db);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            pengingatServiceProvider.overrideWithValue(PengingatPalsu()),
            animasiLatarProvider.overrideWithValue(false),
          ],
          child: const CatatUangApp(),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    expect(find.text('Catatan baru'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('layar perkenalan muncul sekali, lalu masuk beranda', (tester) async {
    final db = AppDatabase.untukTes(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    addTearDown(db.close);
    final pengingat = PengingatPalsu();
    await tester.runAsync(() async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            pengingatServiceProvider.overrideWithValue(pengingat),
            animasiLatarProvider.overrideWithValue(false),
          ],
          child: const CatatUangApp(),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    expect(find.text('Halo, aku Koko!'), findsOneWidget);
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Nyalakan pengingat & mulai'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    expect(pengingat.izinDiminta, isTrue);
    // Pengguna baru: kartu ajakan catat pertama muncul di beranda.
    expect(find.text('Yuk catat pengeluaran pertamamu!'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}

/// Pengganti layanan notifikasi selama tes (tes tidak berjalan di HP sungguhan).
class PengingatPalsu extends PengingatService {
  bool izinDiminta = false;

  @override
  Future<void> jadwalkanUlang(List<TagihanData> tagihan, {required bool aktif}) async {}

  @override
  Future<bool> mintaIzin() async => izinDiminta = true;
}
