// Mengatur notifikasi lokal untuk pengingat tagihan.
//
// Catatan kebijakan Play Store: kita TIDAK memakai izin "exact alarm".
// Notifikasi dijadwalkan dengan mode inexact (tidak harus tepat ke menit),
// jadi bisa muncul sedikit lewat dari jam 08.00. Untuk pengingat tagihan
// ini sudah cukup, dan aplikasi tidak perlu izin khusus.

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../../core/database/app_database.dart';
import '../../pengaturan/data/pengaturan_repository.dart';
import '../../tagihan/data/tagihan_repository.dart';
import '../domain/jadwal_pengingat.dart';

class PengingatService {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _siap = false;

  static const _saluran = AndroidNotificationDetails(
    'pengingat_tagihan',
    'Pengingat tagihan',
    channelDescription: 'Pengingat H-3, H-1, dan hari H jatuh tempo tagihan',
    importance: Importance.high,
    priority: Priority.high,
  );

  Future<void> siapkan() async {
    if (_siap || kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    tzdata.initializeTimeZones();
    try {
      final zona = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zona.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notifikasi'),
      ),
    );
    _siap = true;
  }

  /// Meminta izin notifikasi (Android 13 ke atas). Mengembalikan true kalau diizinkan.
  Future<bool> mintaIzin() async {
    await siapkan();
    final android = _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    return await android?.requestNotificationsPermission() ?? false;
  }

  /// Menghapus semua jadwal lama lalu membuat ulang dari daftar tagihan aktif.
  Future<void> jadwalkanUlang(List<TagihanData> tagihan, {required bool aktif}) async {
    await siapkan();
    if (!_siap) return;
    await _plugin.cancelAllPendingNotifications();
    if (!aktif) return;

    final sekarang = DateTime.now();
    final semua = [for (final t in tagihan) ...jadwalUntukTagihan(t, sekarang: sekarang)]
      ..sort((a, b) => a.waktu.compareTo(b.waktu));
    final ringkasan = jadwalRingkasanBulanan(
      sekarang: sekarang,
      namaBulanIni: DateFormat('MMMM', 'id_ID').format(sekarang),
    );
    // Android membatasi jumlah alarm per aplikasi, jadi ambil yang terdekat saja.
    for (final j in [ringkasan, ...semua.take(60)]) {
      await _plugin.zonedSchedule(
        id: j.id,
        scheduledDate: tz.TZDateTime.from(j.waktu, tz.local),
        notificationDetails: const NotificationDetails(android: _saluran),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: j.judul,
        body: j.isi,
      );
    }
  }
}

final pengingatServiceProvider = Provider((ref) => PengingatService());

/// Setiap kali daftar tagihan atau pengaturan pengingat berubah,
/// jadwal notifikasi dibuat ulang secara otomatis.
final sinkronPengingatProvider = Provider<void>((ref) {
  final tagihan = ref.watch(tagihanAktifProvider).value;
  final aktif = ref.watch(pengingatAktifProvider).value;
  if (tagihan == null || aktif == null) return;
  ref.read(pengingatServiceProvider).jadwalkanUlang(tagihan, aktif: aktif).catchError(
        (Object e) => debugPrint('Gagal menjadwalkan pengingat: $e'),
      );
});
