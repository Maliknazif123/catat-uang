// Menerima "aksi" dari luar aplikasi: widget layar utama "+ Catat" dan
// pintasan saat ikon aplikasi ditekan lama. Kode Android-nya ada di
// android/app/src/main/kotlin/id/catatuang/app/MainActivity.kt.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const _saluran = MethodChannel('catat_uang/aksi');

/// Nama aksi yang dikirim widget/pintasan untuk membuka lembar catatan baru.
const aksiCatat = 'catat';

/// Mulai mendengarkan aksi. [onAksi] dipanggil untuk aksi saat aplikasi
/// dibuka dari widget, dan setiap kali widget ditekan lagi.
Future<void> dengarkanAksiLuar(void Function(String aksi) onAksi) async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
  _saluran.setMethodCallHandler((call) async {
    if (call.method == 'aksi' && call.arguments is String) {
      onAksi(call.arguments as String);
    }
  });
  try {
    final awal = await _saluran.invokeMethod<String>('ambilAksiAwal');
    if (awal != null) onAksi(awal);
  } on MissingPluginException {
    // Terjadi saat tes otomatis (tidak ada kode Android). Aman diabaikan.
  } on PlatformException catch (e) {
    debugPrint('Gagal membaca aksi awal: $e');
  }
}
