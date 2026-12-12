// Membuat gambar tangkapan layar untuk pratinjau desain:
//   flutter test --run-skipped test/tangkapan --update-goldens
@Tags(['tangkapan'])
library;

import 'dart:io';

import 'package:catat_uang/app.dart';
import 'package:catat_uang/core/database/app_database.dart';
import 'package:catat_uang/core/providers.dart';
import 'package:catat_uang/core/widgets/koko.dart';
import 'package:catat_uang/features/cuaca/data/cuaca_repository.dart';
import 'package:catat_uang/features/cuaca/domain/cuaca.dart';
import 'package:catat_uang/features/pengingat/data/pengingat_service.dart';
import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

class _PengingatPalsu extends PengingatService {
  @override
  Future<void> jadwalkanUlang(List<TagihanData> tagihan, {required bool aktif}) async {}
}

Future<void> _muatFont() async {
  final loader = FontLoader('PlusJakartaSans');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    loader.addFont(Future.value(ByteData.sublistView(File('assets/fonts/PlusJakartaSans-$w.ttf').readAsBytesSync())));
  }
  await loader.load();
  // Ikon material
  final root = Platform.environment['FLUTTER_ROOT'] ?? '/home/user/flutter';
  final ikon = FontLoader('MaterialIcons')
    ..addFont(
      Future.value(
        ByteData.sublistView(
          File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf').readAsBytesSync(),
        ),
      ),
    );
  await ikon.load();
}

Future<void> _isiContoh(AppDatabase db) async {
  final s = DateTime.now();
  final k = {for (final x in await db.select(db.kategori).get()) '${x.nama}-${x.jenis.name}': x.id};
  Future<void> t(String kat, int n, int hari, {bool masuk = false, String c = ''}) => db
      .into(db.transaksi)
      .insert(
        TransaksiCompanion.insert(
          jenis: masuk ? JenisTransaksi.pemasukan : JenisTransaksi.pengeluaran,
          nominal: n,
          kategoriId: k['$kat-${masuk ? 'pemasukan' : 'pengeluaran'}']!,
          catatan: Value(c),
          tanggal: DateTime(s.year, s.month, hari, 12),
        ),
      );
  await t('Gaji', 8500000, 1, masuk: true, c: 'Gaji bulanan');
  await t('Makan', 45000, 2);
  await t('Transport', 120000, 3);
  await t('Belanja', 650000, 6, c: 'Belanja bulanan');
  await t('Makan', 380000, 9);
  await t('Tagihan', 420000, 10, c: 'Listrik');
  await t('Makan', 260000, s.day.clamp(1, 28));
  await t('Transport', 90000, s.day.clamp(1, 28));
  await db
      .into(db.anggaran)
      .insert(AnggaranCompanion.insert(kategoriId: Value(k['Makan-pengeluaran']!), nominal: 800000));
  await db
      .into(db.anggaran)
      .insert(AnggaranCompanion.insert(kategoriId: Value(k['Belanja-pengeluaran']!), nominal: 1500000));
  await db
      .into(db.tagihan)
      .insert(
        TagihanCompanion.insert(
          nama: 'Cicilan motor',
          nominal: 750000,
          kategoriId: k['Cicilan-pengeluaran']!,
          jatuhTempo: DateTime(s.year, s.month, s.day + 2),
          hariAcuan: (s.day + 2).clamp(1, 28),
          perulangan: Perulangan.bulanan,
          tenorTotal: const Value(12),
          tenorDibayar: const Value(3),
        ),
      );
  await db
      .into(db.tagihan)
      .insert(
        TagihanCompanion.insert(
          nama: 'Internet',
          nominal: 330000,
          kategoriId: k['Tagihan-pengeluaran']!,
          jatuhTempo: DateTime(s.year, s.month, s.day + 9),
          hariAcuan: 20,
          perulangan: Perulangan.bulanan,
        ),
      );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  Future<void> potret(
    WidgetTester tester,
    String berkas, {
    bool gelap = false,
    String? warna,
    int? jam,
    Cuaca? cuaca,
    double skalaHuruf = 1,
    bool kenalan = true,
    bool kosong = false,
    bool pulau = false,
    bool mendatar = false,
    Future<void> Function(WidgetTester)? aksi,
  }) async {
    await tester.runAsync(_muatFont);
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);
    tester.view.physicalSize = mendatar ? const Size(2340, 1080) : const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    if (pulau || mendatar) {
      // Meniru HP dengan dynamic island / poni kamera: 59 dp di sisi kamera.
      final sisi = FakeViewPadding(
        top: mendatar ? 24 * 2.75 : 59 * 2.75,
        left: mendatar ? 59 * 2.75 : 0,
        bottom: 24 * 2.75,
      );
      tester.view.padding = sisi;
      tester.view.viewPadding = sisi;
    }
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = skalaHuruf;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final db = AppDatabase.untukTes(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    addTearDown(db.close);
    await tester.runAsync(() async {
      if (!kosong) await _isiContoh(db);
      if (kenalan) {
        await db.into(db.pengaturan).insert(PengaturanCompanion.insert(kunci: 'sudah_kenalan', nilai: 'true'));
      }
      if (gelap) {
        await db.into(db.pengaturan).insert(PengaturanCompanion.insert(kunci: 'tema', nilai: 'dark'));
      }
      if (cuaca != null) {
        await db.into(db.pengaturan).insert(PengaturanCompanion.insert(kunci: 'latar_cuaca', nilai: 'true'));
        // Tanpa peringatan anggaran supaya pesan cuaca Koko terlihat.
        await db.delete(db.anggaran).go();
      }
      if (warna != null) {
        await db.into(db.pengaturan).insert(PengaturanCompanion.insert(kunci: 'tema_warna', nilai: warna));
      }
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            pengingatServiceProvider.overrideWithValue(_PengingatPalsu()),
            animasiLatarProvider.overrideWithValue(false),
            if (jam != null)
              jamProvider.overrideWithValue(() {
                final n = DateTime.now();
                return DateTime(n.year, n.month, n.day, jam);
              }),
            if (cuaca != null) cuacaProvider.overrideWith((ref) async => cuaca),
          ],
          child: const CatatUangApp(),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();
    if (aksi != null) {
      await aksi(tester);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
      await tester.pumpAndSettle();
    }
    await expectLater(find.byType(CatatUangApp), matchesGoldenFile('gambar/$berkas.png'));
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
  }

  for (final gelap in [false, true]) {
    for (final (nama, tab) in [('beranda', 0), ('catatan', 1), ('tagihan', 2), ('anggaran', 3)]) {
      testWidgets('$nama ${gelap ? 'gelap' : 'terang'}', (tester) async {
        await potret(
          tester,
          '$nama-${gelap ? 'gelap' : 'terang'}',
          gelap: gelap,
          aksi: tab == 0 ? null : (t) => t.tap(find.byType(NavigationDestination).at(tab)),
        );
      });
    }
  }

  for (final (nama, jam, cuaca) in [
    ('pagi-cerah', 7, Cuaca.cerah),
    ('siang-cerah', 12, Cuaca.cerah),
    ('sore-berawan', 16, Cuaca.berawan),
    ('malam-cerah', 20, Cuaca.cerah),
    ('malam-berawan', 21, Cuaca.berawan),
    ('malam-hujan', 22, Cuaca.hujan),
  ]) {
    testWidgets('langit $nama', (tester) async {
      await potret(tester, 'langit-$nama', jam: jam, cuaca: cuaca);
    });
  }

  testWidgets('koko semua aksesori', (tester) async {
    tester.view.physicalSize = const Size(4 * 140 * 2, 150 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ColoredBox(
          color: const Color(0xFF1E9E86),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [for (final a in AksesoriKoko.values) Koko(ukuran: 96, aksesori: a)],
          ),
        ),
      ),
    );
    await expectLater(find.byType(Row), matchesGoldenFile('gambar/koko-aksesori.png'));
  });

  testWidgets('beranda pengguna baru', (tester) async {
    await potret(tester, 'beranda-baru', kosong: true, jam: 9);
  });
  testWidgets('perkenalan', (tester) async {
    await potret(tester, 'perkenalan-1', kenalan: false);
  });
  testWidgets('perkenalan halaman terakhir', (tester) async {
    await potret(
      tester,
      'perkenalan-3',
      kenalan: false,
      aksi: (t) async {
        await t.tap(find.text('Lanjut'));
        await t.pumpAndSettle();
        await t.tap(find.text('Lanjut'));
      },
    );
  });

  for (final skala in [1.5, 2.0]) {
    for (final (nama, tab) in [('beranda', 0), ('catatan', 1), ('tagihan', 2), ('anggaran', 3), ('lainnya', 4)]) {
      testWidgets('huruf besar $skala $nama', (tester) async {
        await potret(
          tester,
          'huruf-$skala-$nama',
          skalaHuruf: skala,
          aksi: tab == 0 ? null : (t) => t.tap(find.byType(NavigationDestination).at(tab)),
        );
      });
    }
    testWidgets('huruf besar $skala form', (tester) async {
      await potret(
        tester,
        'huruf-$skala-form',
        skalaHuruf: skala,
        aksi: (t) => t.tap(find.byType(FloatingActionButton)),
      );
    });
    testWidgets('huruf besar $skala rekap', (tester) async {
      await potret(
        tester,
        'huruf-$skala-rekap',
        skalaHuruf: skala,
        aksi: (t) async {
          await t.scrollUntilVisible(find.text('Rekap'), 200);
          await t.pumpAndSettle();
          await t.tap(find.text('Rekap'));
        },
      );
    });
    testWidgets('huruf besar $skala perkenalan', (tester) async {
      await potret(tester, 'huruf-$skala-perkenalan', skalaHuruf: skala, kenalan: false);
    });
  }

  testWidgets('beranda tema pink', (tester) async {
    await potret(tester, 'beranda-pink', warna: 'pink');
  });
  testWidgets('beranda tema ungu gelap', (tester) async {
    await potret(tester, 'beranda-ungu-gelap', gelap: true, warna: 'ungu');
  });
  testWidgets('rekap', (tester) async {
    await potret(
      tester,
      'rekap',
      aksi: (t) async {
        await t.ensureVisible(find.text('Rekap'));
        await t.pumpAndSettle();
        await t.tap(find.text('Rekap'));
      },
    );
  });
  testWidgets('form catat', (tester) async {
    await potret(tester, 'form-catat', aksi: (t) => t.tap(find.byType(FloatingActionButton)));
  });
  testWidgets('lainnya (pilih tema)', (tester) async {
    await potret(tester, 'lainnya', aksi: (t) => t.tap(find.byType(NavigationDestination).at(4)));
  });
  for (final (i, nama) in ['beranda', 'catatan', 'tagihan', 'anggaran', 'lainnya'].indexed) {
    testWidgets('ruang aman dynamic island: $nama', (tester) async {
      await potret(tester, 'pulau-$nama', pulau: true,
          aksi: (t) => t.tap(find.byType(NavigationDestination).at(i)));
    });
    testWidgets('ruang aman mendatar: $nama', (tester) async {
      await potret(tester, 'mendatar-$nama', mendatar: true,
          aksi: (t) => t.tap(find.byType(NavigationDestination).at(i)));
    });
  }
  testWidgets('ruang aman: perkenalan & form', (tester) async {
    await potret(tester, 'pulau-perkenalan', pulau: true, kenalan: false);
  });
  testWidgets('ruang aman: form', (tester) async {
    await potret(tester, 'pulau-form', pulau: true, aksi: (t) => t.tap(find.byType(FloatingActionButton)));
  });
}
