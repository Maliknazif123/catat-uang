import 'package:catat_uang/core/database/app_database.dart';
import 'package:catat_uang/features/beranda/ui/langit.dart';
import 'package:catat_uang/features/cuaca/data/cuaca_repository.dart';
import 'package:catat_uang/features/pengaturan/data/pengaturan_repository.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

class _LokasiPalsu extends LokasiService {
  _LokasiPalsu(this.hasil);
  final (double, double)? hasil;
  @override
  Future<(double, double)?> lokasi() async => hasil;
}

void main() {
  test('kode cuaca WMO', () {
    expect(cuacaDariKode(0), Cuaca.cerah);
    expect(cuacaDariKode(3), Cuaca.berawan);
    expect(cuacaDariKode(45), Cuaca.berawan);
    expect(cuacaDariKode(61), Cuaca.hujan);
    expect(cuacaDariKode(81), Cuaca.hujan);
    expect(cuacaDariKode(95), Cuaca.hujan);
  });

  test('waktu hari', () {
    expect(waktuHari(DateTime(2026, 1, 1, 6)), WaktuHari.pagi);
    expect(waktuHari(DateTime(2026, 1, 1, 12)), WaktuHari.siang);
    expect(waktuHari(DateTime(2026, 1, 1, 16)), WaktuHari.sore);
    expect(waktuHari(DateTime(2026, 1, 1, 19)), WaktuHari.malam);
    expect(waktuHari(DateTime(2026, 1, 1, 2)), WaktuHari.malam);
  });

  testWidgets('latar langit beranimasi tanpa error di semua kondisi', (tester) async {
    for (final waktu in WaktuHari.values) {
      for (final cuaca in Cuaca.values) {
        await tester.pumpWidget(
          SizedBox(
            width: 400,
            height: 300,
            child: LatarLangit(waktu: waktu, cuaca: cuaca),
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 30));
        expect(tester.hasRunningAnimations, isTrue);
      }
    }
    await tester.pumpWidget(const SizedBox());
  });

  group('CuacaRepository', () {
    late AppDatabase db;
    late PengaturanRepository pengaturan;
    setUp(() {
      db = AppDatabase.untukTes(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
      pengaturan = PengaturanRepository(db);
    });
    tearDown(() => db.close());

    test('mengirim koordinat yang dibulatkan, lalu menyimpan hasil 1 jam', () async {
      var panggilan = 0;
      Uri? diminta;
      final klien = MockClient((r) async {
        panggilan++;
        diminta = r.url;
        return http.Response('{"current":{"time":"2026-12-11T01:00","weather_code":63}}', 200);
      });
      final repo = CuacaRepository(pengaturan, _LokasiPalsu((-6.208763, 106.845599)), klien: klien);
      final jam1 = DateTime(2026, 12, 11, 1);
      expect(await repo.ambil(sekarang: jam1), Cuaca.hujan);
      expect(diminta!.queryParameters['latitude'], '-6.21');
      expect(diminta!.queryParameters['longitude'], '106.85');
      expect(await repo.ambil(sekarang: jam1.add(const Duration(minutes: 30))), Cuaca.hujan);
      expect(panggilan, 1, reason: 'masih di bawah 1 jam, pakai simpanan');
      await repo.ambil(sekarang: jam1.add(const Duration(minutes: 61)));
      expect(panggilan, 2);
    });

    test('tanpa izin lokasi = cerah dan tidak menghubungi internet', () async {
      final klien = MockClient((r) async => fail('tidak boleh dipanggil'));
      expect(await CuacaRepository(pengaturan, _LokasiPalsu(null), klien: klien).ambil(), Cuaca.cerah);
    });

    test('internet gagal = pakai cuaca terakhir', () async {
      await pengaturan.simpan(PengaturanRepository.kunciCuacaTerakhir, '3|0');
      final klien = MockClient((r) async => http.Response('error', 500));
      expect(await CuacaRepository(pengaturan, _LokasiPalsu((1, 1)), klien: klien).ambil(), Cuaca.berawan);
    });
  });
}
