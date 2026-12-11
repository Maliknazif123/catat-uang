// Layar perkenalan: muncul sekali saat aplikasi pertama kali dibuka.
// Tiga halaman singkat, lalu minta izin notifikasi untuk pengingat tagihan.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/koko.dart';
import '../../pengaturan/data/pengaturan_repository.dart';
import '../../pengingat/data/pengingat_service.dart';

class _Halaman {
  const _Halaman(this.judul, this.isi, this.ikon, this.aksesori);
  final String judul;
  final String isi;
  final IconData? ikon;
  final AksesoriKoko aksesori;
}

const _daftar = [
  _Halaman(
    'Halo, aku Koko!',
    'Aku bantu kamu mencatat uang masuk dan keluar. Cukup 3 ketukan: nominal, kategori, simpan.',
    null,
    AksesoriKoko.tidakAda,
  ),
  _Halaman(
    'Tagihan nggak kelewat',
    'Catat tagihan dan cicilan sekali saja. Aku ingatkan H-3, H-1, dan hari H sekitar jam 08.00.',
    Icons.notifications_active_rounded,
    AksesoriKoko.kacamata,
  ),
  _Halaman(
    'Datamu aman di HP',
    'Tanpa daftar akun dan tanpa server. Atur anggaran, lihat rekap, dan buat backup kapan saja.',
    Icons.lock_rounded,
    AksesoriKoko.topiTidur,
  ),
];

class PerkenalanPage extends ConsumerStatefulWidget {
  const PerkenalanPage({super.key});

  @override
  ConsumerState<PerkenalanPage> createState() => _PerkenalanPageState();
}

class _PerkenalanPageState extends ConsumerState<PerkenalanPage> {
  final _halaman = PageController();
  int _ke = 0;

  bool get _terakhir => _ke == _daftar.length - 1;

  @override
  void dispose() {
    _halaman.dispose();
    super.dispose();
  }

  Future<void> _selesai({required bool mintaIzin}) async {
    final repo = ref.read(pengaturanRepositoryProvider);
    if (mintaIzin) await ref.read(pengingatServiceProvider).mintaIzin();
    await repo.simpan(PengaturanRepository.kunciSudahKenalan, 'true');
  }

  void _lanjut() => _halaman.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic);

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                child: AnimatedOpacity(
                  opacity: _terakhir ? 0 : 1,
                  duration: const Duration(milliseconds: 200),
                  child: TextButton(
                    onPressed: _terakhir ? null : () => _selesai(mintaIzin: false),
                    child: const Text('Lewati'),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _halaman,
                itemCount: _daftar.length,
                onPageChanged: (i) => setState(() => _ke = i),
                itemBuilder: (context, i) => _IsiHalaman(halaman: _daftar[i]),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _daftar.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _ke ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _ke ? tema.colorScheme.primary : tema.colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton(
                    onPressed: _terakhir ? () => _selesai(mintaIzin: true) : _lanjut,
                    child: Text(_terakhir ? 'Nyalakan pengingat & mulai' : 'Lanjut'),
                  ),
                  // Tinggi tetap supaya tombol utama tidak melompat.
                  SizedBox(
                    height: 48,
                    child: _terakhir
                        ? TextButton(onPressed: () => _selesai(mintaIzin: false), child: const Text('Nanti saja'))
                        : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IsiHalaman extends StatelessWidget {
  const _IsiHalaman({required this.halaman});
  final _Halaman halaman;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final h = halaman;
    return LayoutBuilder(
      builder: (context, batas) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: batas.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Ilustrasi: lingkaran gradasi dengan Koko (dan ikon fitur).
              Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(gradient: context.gaya.gradasi, shape: BoxShape.circle),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Koko(ukuran: h.ikon == null ? 130 : 110, aksesori: h.aksesori),
                    if (h.ikon != null)
                      Positioned(
                        right: 18,
                        top: 26,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: tema.colorScheme.surface,
                            shape: BoxShape.circle,
                            boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 12)],
                          ),
                          child: Icon(h.ikon, color: tema.colorScheme.primary, size: 30),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 36),
              Text(
                h.judul,
                textAlign: TextAlign.center,
                style: tema.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Text(
                h.isi,
                textAlign: TextAlign.center,
                style: tema.textTheme.bodyLarge?.copyWith(color: tema.colorScheme.onSurfaceVariant, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
