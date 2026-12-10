// Tema warna & bentuk aplikasi untuk mode terang dan gelap.
//
// Mau ganti warna utama? Cukup ubah [warnaUtama]. Semua warna lain
// (tombol, kartu, menu) otomatis menyesuaikan.

import 'package:material_ui/material_ui.dart';

const warnaUtama = Color(0xFF0E9F88); // hijau toska
const namaFont = 'PlusJakartaSans';

/// Gradasi kartu saldo di beranda.
const gradasiSaldo = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF0B8B78), Color(0xFF14B89C), Color(0xFF5ED3B4)],
);

/// Warna untuk uang masuk / keluar, dipakai di seluruh aplikasi.
const warnaPemasukan = Color(0xFF1E8E4E);
const warnaPemasukanGelap = Color(0xFF6EDC9A);
const warnaPengeluaran = Color(0xFFD64545);
const warnaPengeluaranGelap = Color(0xFFFF8A80);

/// Kelengkungan sudut yang dipakai bersama.
const radiusKartu = 20.0;
const radiusInput = 14.0;

ThemeData _buatTema(Brightness kecerahan) {
  final gelap = kecerahan == Brightness.dark;
  final skema = ColorScheme.fromSeed(
    seedColor: warnaUtama,
    brightness: kecerahan,
    dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
  ).copyWith(
    surface: gelap ? const Color(0xFF0E1413) : const Color(0xFFF5F8F7),
    surfaceContainerLow: gelap ? const Color(0xFF161E1C) : Colors.white,
    surfaceContainer: gelap ? const Color(0xFF1B2422) : const Color(0xFFEDF3F1),
  );
  final dasar = ThemeData(
    colorScheme: skema,
    useMaterial3: true,
    fontFamily: namaFont,
    scaffoldBackgroundColor: skema.surface,
  );
  final bentukTombol = RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusInput));
  const ukuranTombol = Size(64, 52);
  const hurufTombol = TextStyle(fontFamily: namaFont, fontWeight: FontWeight.w600, fontSize: 15);

  return dasar.copyWith(
    textTheme: dasar.textTheme.copyWith(
      headlineLarge: dasar.textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w700),
      headlineMedium: dasar.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
      titleLarge: dasar.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      titleMedium: dasar.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: skema.surface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: namaFont,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: skema.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: skema.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusKartu),
        side: BorderSide(color: skema.outlineVariant.withValues(alpha: gelap ? 0.4 : 0.5)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: skema.surfaceContainer,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusInput),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusInput),
        borderSide: BorderSide(color: skema.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusInput),
        borderSide: BorderSide(color: skema.error),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: ukuranTombol, shape: bentukTombol, textStyle: hurufTombol),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: ukuranTombol,
        shape: bentukTombol,
        textStyle: hurufTombol,
        side: BorderSide(color: skema.outlineVariant),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        minimumSize: const Size(0, 48),
        shape: bentukTombol,
        textStyle: hurufTombol.copyWith(fontSize: 14),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      side: BorderSide(color: skema.outlineVariant),
      labelStyle: const TextStyle(fontFamily: namaFont, fontWeight: FontWeight.w500),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: gelap ? const Color(0xFF5ED3B4) : warnaUtama,
      foregroundColor: gelap ? const Color(0xFF00382F) : Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 70,
      elevation: 0,
      backgroundColor: skema.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      indicatorColor: skema.primary.withValues(alpha: gelap ? 0.25 : 0.14),
      indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
            fontFamily: namaFont,
            fontSize: 12,
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
          )),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: skema.surfaceContainerLow,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: skema.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    listTileTheme: const ListTileThemeData(contentPadding: EdgeInsets.symmetric(horizontal: 16)),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      linearTrackColor: skema.surfaceContainer,
      linearMinHeight: 8,
      borderRadius: BorderRadius.circular(4),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusInput)),
    ),
    dividerTheme: DividerThemeData(color: skema.outlineVariant.withValues(alpha: 0.5), space: 1),
  );
}

final temaTerang = _buatTema(Brightness.light);
final temaGelap = _buatTema(Brightness.dark);

extension WarnaUang on BuildContext {
  bool get _gelap => Theme.of(this).brightness == Brightness.dark;
  Color get warnaMasuk => _gelap ? warnaPemasukanGelap : warnaPemasukan;
  Color get warnaKeluar => _gelap ? warnaPengeluaranGelap : warnaPengeluaran;
}
