// Mengambil cuaca saat ini berdasarkan lokasi perkiraan HP.
//
// Privasi:
// - Fitur ini MATI sampai pengguna menyalakannya di menu Lainnya.
// - Hanya izin lokasi perkiraan (coarse), koordinat dibulatkan ke 2 angka
//   desimal (sekitar 1 km) sebelum dikirim ke Open-Meteo.
// - Lokasi tidak disimpan. Yang disimpan hanya kode cuaca + jam ambilnya,
//   supaya tidak meminta data lagi sebelum 1 jam.

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import '../../pengaturan/data/pengaturan_repository.dart';
import '../domain/cuaca.dart';

const masaBerlakuCuaca = Duration(hours: 1);

/// Bagian yang bicara dengan GPS. Dipisah supaya bisa diganti saat tes.
class LokasiService {
  /// Minta izin lokasi. Mengembalikan true kalau diizinkan.
  Future<bool> mintaIzin() async {
    var izin = await Geolocator.checkPermission();
    if (izin == LocationPermission.denied) izin = await Geolocator.requestPermission();
    return izin == LocationPermission.always || izin == LocationPermission.whileInUse;
  }

  /// Lokasi perkiraan, atau null kalau izin tidak ada / lokasi mati.
  /// Tidak pernah memunculkan dialog izin.
  Future<(double, double)?> lokasi() async {
    final izin = await Geolocator.checkPermission();
    if (izin != LocationPermission.always && izin != LocationPermission.whileInUse) return null;
    final terakhir = await Geolocator.getLastKnownPosition();
    final posisi =
        terakhir ??
        await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 10)),
        );
    return (posisi.latitude, posisi.longitude);
  }
}

class CuacaRepository {
  CuacaRepository(this._pengaturan, this._lokasi, {http.Client? klien}) : _klien = klien ?? http.Client();
  final PengaturanRepository _pengaturan;
  final LokasiService _lokasi;
  final http.Client _klien;

  static Uri alamat(double lat, double lon) => Uri.https('api.open-meteo.com', '/v1/forecast', {
    'latitude': lat.toStringAsFixed(2),
    'longitude': lon.toStringAsFixed(2),
    'current': 'weather_code',
  });

  /// Cuaca sekarang. Kalau gagal (tanpa internet, izin dicabut), pakai
  /// simpanan terakhir; kalau tidak ada, anggap cerah.
  Future<Cuaca> ambil({DateTime? sekarang}) async {
    final kini = sekarang ?? DateTime.now();
    final simpanan = _bacaSimpanan(await _pengaturan.baca(PengaturanRepository.kunciCuacaTerakhir));
    if (simpanan != null && kini.difference(simpanan.$2) < masaBerlakuCuaca) {
      return cuacaDariKode(simpanan.$1);
    }
    try {
      final lokasi = await _lokasi.lokasi();
      if (lokasi == null) return simpanan == null ? Cuaca.cerah : cuacaDariKode(simpanan.$1);
      final jawab = await _klien.get(alamat(lokasi.$1, lokasi.$2)).timeout(const Duration(seconds: 10));
      if (jawab.statusCode != 200) throw http.ClientException('status ${jawab.statusCode}');
      final kode = ((jsonDecode(jawab.body) as Map)['current'] as Map)['weather_code'] as num;
      await _pengaturan.simpan(
        PengaturanRepository.kunciCuacaTerakhir,
        '${kode.toInt()}|${kini.millisecondsSinceEpoch}',
      );
      return cuacaDariKode(kode.toInt());
    } catch (_) {
      return simpanan == null ? Cuaca.cerah : cuacaDariKode(simpanan.$1);
    }
  }

  static (int, DateTime)? _bacaSimpanan(String? s) {
    final bagian = s?.split('|');
    if (bagian == null || bagian.length != 2) return null;
    final kode = int.tryParse(bagian[0]);
    final ms = int.tryParse(bagian[1]);
    if (kode == null || ms == null) return null;
    return (kode, DateTime.fromMillisecondsSinceEpoch(ms));
  }
}

final lokasiServiceProvider = Provider((ref) => LokasiService());

final cuacaRepositoryProvider = Provider(
  (ref) => CuacaRepository(ref.watch(pengaturanRepositoryProvider), ref.watch(lokasiServiceProvider)),
);

/// Cuaca untuk latar beranda. Selalu cerah kalau fitur dimatikan.
final cuacaProvider = FutureProvider<Cuaca>((ref) async {
  final aktif = ref.watch(latarCuacaAktifProvider).value ?? false;
  if (!aktif) return Cuaca.cerah;
  return ref.watch(cuacaRepositoryProvider).ambil();
});
