// Tema warna & bentuk aplikasi untuk mode terang dan gelap.
//
// Mau ganti warna utama? Cukup ubah [warnaUtama]. Semua warna lain
// (tombol, kartu, menu) otomatis menyesuaikan.

import 'package:material_ui/material_ui.dart';

const namaFont = 'PlusJakartaSans';

/// Kuning koin: warna aksen yang sama di semua tema (dipakai maskot Koko).
const warnaKoin = Color(0xFFFFC43D);

/// Pilihan tema warna. Bisa diganti pengguna di menu Lainnya.
/// Mau menambah tema? Tambahkan satu baris baru di sini.
enum TemaWarna {
  mint('Mint', Color(0xFF12A98A), [Color(0xFF0E9C80), Color(0xFF26BF9B), Color(0xFF7FE0C2)],
      Color(0xFFF2FBF7)),
  pink('Pink', Color(0xFFE2557F), [Color(0xFFDB4A78), Color(0xFFF07399), Color(0xFFF9A9C1)],
      Color(0xFFFFF4F7)),
  biru('Biru', Color(0xFF3B7BF2), [Color(0xFF2F6BE8), Color(0xFF5B93F7), Color(0xFF9CC2FF)],
      Color(0xFFF3F7FF)),
  ungu('Ungu', Color(0xFF8B5CF6), [Color(0xFF7C4DEB), Color(0xFFA07CF7), Color(0xFFC9B3FF)],
      Color(0xFFF7F3FF));

  const TemaWarna(this.nama, this.utama, this.gradasi, this.latarTerang);
  final String nama;
  final Color utama;
  final List<Color> gradasi;
  final Color latarTerang;

  static TemaWarna dariNama(String? n) =>
      values.firstWhere((t) => t.name == n, orElse: () => TemaWarna.mint);
}

/// Gaya tambahan khusus aplikasi ini (gradasi header, dll).
/// Dibaca di widget dengan: context.gaya
class GayaCatat extends ThemeExtension<GayaCatat> {
  const GayaCatat({required this.gradasi, required this.tema});
  final LinearGradient gradasi;
  final TemaWarna tema;

  @override
  GayaCatat copyWith({LinearGradient? gradasi, TemaWarna? tema}) =>
      GayaCatat(gradasi: gradasi ?? this.gradasi, tema: tema ?? this.tema);

  @override
  GayaCatat lerp(GayaCatat? other, double t) => t < 0.5 || other == null ? this : other;
}

extension AmbilGaya on BuildContext {
  GayaCatat get gaya => Theme.of(this).extension<GayaCatat>()!;
}

/// Warna untuk uang masuk / keluar, dipakai di seluruh aplikasi.
const warnaPemasukan = Color(0xFF1E8E4E);
const warnaPemasukanGelap = Color(0xFF6EDC9A);
const warnaPengeluaran = Color(0xFFD64545);
const warnaPengeluaranGelap = Color(0xFFFF8A80);

/// Kelengkungan sudut yang dipakai bersama.
const radiusKartu = 20.0;
const radiusInput = 14.0;

ThemeData buatTema(Brightness kecerahan, TemaWarna palet) {
  final gelap = kecerahan == Brightness.dark;
  final dasarSkema = ColorScheme.fromSeed(
    seedColor: palet.utama,
    brightness: kecerahan,
    dynamicSchemeVariant: DynamicSchemeVariant.tonalSpot,
  );
  final skema = dasarSkema.copyWith(
    primary: gelap ? palet.gradasi.last : palet.utama,
    onPrimary: gelap ? const Color(0xFF15121A) : Colors.white,
    surface: gelap ? Color.lerp(const Color(0xFF101213), palet.utama, 0.05) : palet.latarTerang,
    surfaceContainerLow: gelap ? Color.lerp(const Color(0xFF181B1C), palet.utama, 0.07) : Colors.white,
    surfaceContainer: gelap
        ? Color.lerp(const Color(0xFF1E2223), palet.utama, 0.09)
        : Color.lerp(palet.latarTerang, palet.utama, 0.07),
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
    extensions: [
      GayaCatat(
        tema: palet,
        gradasi: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gelap
              ? [for (final c in palet.gradasi) Color.lerp(c, Colors.black, 0.25)!]
              : palet.gradasi,
        ),
      ),
    ],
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
      labelStyle: TextStyle(fontFamily: namaFont, fontWeight: FontWeight.w600, color: skema.onSurface),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: skema.primary,
      foregroundColor: skema.onPrimary,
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


extension WarnaUang on BuildContext {
  bool get _gelap => Theme.of(this).brightness == Brightness.dark;
  Color get warnaMasuk => _gelap ? warnaPemasukanGelap : warnaPemasukan;
  Color get warnaKeluar => _gelap ? warnaPengeluaranGelap : warnaPengeluaran;
}
