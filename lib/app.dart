// Kerangka aplikasi: tema, bahasa, dan menu bawah.

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/platform/aksi_luar.dart';
import 'core/theme/app_theme.dart';
import 'features/anggaran/ui/anggaran_page.dart';
import 'features/cuaca/data/cuaca_repository.dart';
import 'features/beranda/ui/beranda_page.dart';
import 'features/pengaturan/data/pengaturan_repository.dart';
import 'features/pengingat/data/pengingat_service.dart';
import 'features/pengaturan/ui/pengaturan_page.dart';
import 'features/perkenalan/ui/perkenalan_page.dart';
import 'features/tagihan/ui/tagihan_page.dart';
import 'features/transaksi/ui/catatan_page.dart';
import 'features/transaksi/ui/form_transaksi_sheet.dart';

class CatatUangApp extends ConsumerWidget {
  const CatatUangApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(modeTemaProvider).value ?? ThemeMode.system;
    final warna = ref.watch(temaWarnaProvider).value ?? TemaWarna.mint;
    return MaterialApp(
      title: 'Catat Uang',
      debugShowCheckedModeBanner: false,
      theme: buatTema(Brightness.light, warna),
      darkTheme: buatTema(Brightness.dark, warna),
      themeMode: mode,
      locale: const Locale('id', 'ID'),
      supportedLocales: const [Locale('id', 'ID')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      // Huruf HP boleh diperbesar sampai 1,5x. Lebih dari itu angka Rupiah
      // dan nama kategori mulai terpotong di tengah kata.
      builder: (context, child) {
        final isi = MediaQuery.withClampedTextScaling(maxScaleFactor: 1.5, child: child!);
        if (!kIsWeb) {
          // Saat HP dimiringkan, kamera / dynamic island ada di sisi kiri atau kanan.
          // Geser isi supaya tidak tertutup. Atas & bawah sudah diurus AppBar dan menu bawah.
          return ColoredBox(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: SafeArea(top: false, bottom: false, child: isi),
          );
        }
        // Versi demo di browser: tampil seukuran HP di tengah layar.
        return ColoredBox(
          color: const Color(0xFF0E1413),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: ClipRect(child: isi),
            ),
          ),
        );
      },
      home: switch (ref.watch(sudahKenalanProvider)) {
        AsyncData(value: true) => const Kerangka(),
        AsyncData(value: false) => const PerkenalanPage(),
        AsyncError() => const Kerangka(),
        _ => const Scaffold(), // masih memuat (sekejap)
      },
    );
  }
}

/// Layar utama dengan menu bawah (Beranda, Catatan, Tagihan, Anggaran, Lainnya).
class Kerangka extends ConsumerStatefulWidget {
  const Kerangka({super.key});

  @override
  ConsumerState<Kerangka> createState() => _KerangkaState();
}

class _KerangkaState extends ConsumerState<Kerangka> {
  int _halaman = 0;
  bool _formTerbuka = false;

  @override
  void initState() {
    super.initState();
    // Tunggu layar pertama selesai digambar, baru dengarkan widget/pintasan.
    WidgetsBinding.instance.addPostFrameCallback((_) => dengarkanAksiLuar(_jalankanAksi));
    // Saat aplikasi dibuka lagi, cek cuaca (dan jam) terbaru untuk latar beranda.
    _siklus = AppLifecycleListener(
      onResume: () {
        ref.invalidate(cuacaProvider);
        setState(() {});
      },
    );
  }

  late final AppLifecycleListener _siklus;

  @override
  void dispose() {
    _siklus.dispose();
    super.dispose();
  }

  Future<void> _jalankanAksi(String aksi) async {
    if (!mounted || aksi != aksiCatat || _formTerbuka) return;
    // Tutup halaman lain yang sedang terbuka supaya lembar catatan muncul di atas.
    Navigator.of(context).popUntil((r) => r.isFirst);
    setState(() => _halaman = 0);
    _formTerbuka = true;
    await bukaFormTransaksi(context);
    _formTerbuka = false;
  }

  @override
  Widget build(BuildContext context) {
    // Menjaga jadwal notifikasi pengingat tetap sesuai daftar tagihan.
    ref.watch(sinkronPengingatProvider);
    final halaman = [
      BerandaPage(keTagihan: () => setState(() => _halaman = 2), keAnggaran: () => setState(() => _halaman = 3)),
      const CatatanPage(),
      const TagihanPage(),
      const AnggaranPage(),
      const PengaturanPage(),
    ];
    return Scaffold(
      body: IndexedStack(index: _halaman, children: halaman),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _halaman,
        onDestinationSelected: (i) => setState(() => _halaman = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Beranda'),
          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt),
            label: 'Catatan',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Tagihan',
          ),
          NavigationDestination(
            icon: Icon(Icons.savings_outlined),
            selectedIcon: Icon(Icons.savings),
            label: 'Anggaran',
          ),
          NavigationDestination(icon: Icon(Icons.more_horiz), label: 'Lainnya'),
        ],
      ),
    );
  }
}
