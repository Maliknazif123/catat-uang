// Tema warna aplikasi untuk mode terang dan gelap.

import 'package:material_ui/material_ui.dart';

const _warnaUtama = Color(0xFF00897B); // hijau toska

/// Warna untuk uang masuk / keluar, dipakai di seluruh aplikasi.
const warnaPemasukan = Color(0xFF2E7D32);
const warnaPemasukanGelap = Color(0xFF81C784);
const warnaPengeluaran = Color(0xFFC62828);
const warnaPengeluaranGelap = Color(0xFFEF9A9A);

ThemeData _buatTema(Brightness kecerahan) {
  final skema = ColorScheme.fromSeed(
    seedColor: _warnaUtama,
    brightness: kecerahan,
  );
  // Ukuran huruf mengikuti pengaturan "Ukuran font" di HP pengguna,
  // jadi yang butuh huruf lebih besar cukup mengubahnya di Setelan HP.
  final dasar = ThemeData(colorScheme: skema, useMaterial3: true);
  return dasar.copyWith(
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
    cardTheme: const CardThemeData(margin: EdgeInsets.zero),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

final temaTerang = _buatTema(Brightness.light);
final temaGelap = _buatTema(Brightness.dark);

extension WarnaUang on BuildContext {
  bool get _gelap => Theme.of(this).brightness == Brightness.dark;
  Color get warnaMasuk => _gelap ? warnaPemasukanGelap : warnaPemasukan;
  Color get warnaKeluar => _gelap ? warnaPengeluaranGelap : warnaPengeluaran;
}
