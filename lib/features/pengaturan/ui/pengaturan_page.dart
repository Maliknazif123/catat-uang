import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../cadangan/ui/menu_cadangan.dart';
import '../../kategori/ui/kelola_kategori_page.dart';
import '../../pengingat/data/pengingat_service.dart';
import '../../cuaca/data/cuaca_repository.dart';
import '../data/pengaturan_repository.dart';
import 'kebijakan_privasi_page.dart';

class PengaturanPage extends ConsumerWidget {
  const PengaturanPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(modeTemaProvider).value ?? ThemeMode.system;
    return Scaffold(
      appBar: AppBar(title: const Text('Lainnya')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.category_outlined),
            title: const Text('Kelola kategori'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const KelolaKategoriPage())),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_active_outlined),
            title: const Text('Notifikasi pengingat'),
            subtitle: const Text('Tagihan (H-3, H-1, hari H) dan ringkasan tiap awal bulan, sekitar jam 08.00'),
            value: ref.watch(pengingatAktifProvider).value ?? true,
            onChanged: (nyala) async {
              if (nyala) await ref.read(pengingatServiceProvider).mintaIzin();
              await ref.read(pengaturanRepositoryProvider).simpan(PengaturanRepository.kunciPengingat, '$nyala');
            },
          ),
          const Divider(),
          const Padding(padding: EdgeInsets.fromLTRB(16, 8, 16, 8), child: Text('Tampilan')),
          SwitchListTile(
            secondary: const Icon(Icons.wb_cloudy_outlined),
            title: const Text('Latar ikut cuaca'),
            subtitle: const Text(
              'Beranda menampilkan cerah, mendung, atau hujan sesuai lokasimu. '
              'Butuh izin lokasi perkiraan dan internet. Lokasi tidak disimpan.',
            ),
            value: ref.watch(latarCuacaAktifProvider).value ?? false,
            onChanged: (nyala) async {
              final messenger = ScaffoldMessenger.of(context);
              final repo = ref.read(pengaturanRepositoryProvider);
              if (nyala && !await ref.read(lokasiServiceProvider).mintaIzin()) {
                messenger.showSnackBar(
                  const SnackBar(content: Text('Izin lokasi tidak diberikan, latar tetap ikut jam saja')),
                );
                return;
              }
              await repo.simpan(PengaturanRepository.kunciLatarCuaca, '$nyala');
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: _LabelMuat('Otomatis'),
                  icon: Icon(Icons.brightness_auto),
                ),
                ButtonSegment(value: ThemeMode.light, label: _LabelMuat('Terang'), icon: Icon(Icons.light_mode)),
                ButtonSegment(value: ThemeMode.dark, label: _LabelMuat('Gelap'), icon: Icon(Icons.dark_mode)),
              ],
              selected: {mode},
              onSelectionChanged: (s) =>
                  ref.read(pengaturanRepositoryProvider).simpan(PengaturanRepository.kunciTema, s.first.name),
            ),
          ),
          const SizedBox(height: 16),
          const _PilihWarna(),
          const SizedBox(height: 16),
          const Divider(),
          const Padding(padding: EdgeInsets.fromLTRB(16, 8, 16, 0), child: Text('Data')),
          const MenuCadangan(),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Kebijakan privasi'),
            subtitle: const Text('Tanpa login dan tanpa server. Data tersimpan di HP ini.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const KebijakanPrivasiPage())),
          ),
        ],
      ),
    );
  }
}

/// Pilihan tema warna berupa lingkaran-lingkaran gradasi.
class _PilihWarna extends ConsumerWidget {
  const _PilihWarna();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dipilih = ref.watch(temaWarnaProvider).value ?? TemaWarna.mint;
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (final w in TemaWarna.values)
            Semantics(
              button: true,
              selected: w == dipilih,
              label: 'Tema ${w.nama}',
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => ref.read(pengaturanRepositoryProvider).simpan(PengaturanRepository.kunciWarna, w.name),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(colors: w.gradasi),
                          border: Border.all(
                            color: w == dipilih ? tema.colorScheme.onSurface : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: w == dipilih ? const Icon(Icons.check_rounded, color: Colors.white) : null,
                      ),
                      const SizedBox(height: 6),
                      Text(w.nama, style: tema.textTheme.labelMedium),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Label tombol yang mengecil sendiri kalau tidak muat (huruf HP besar),
/// supaya kata tidak terpotong di tengah.
class _LabelMuat extends StatelessWidget {
  const _LabelMuat(this.teks);
  final String teks;

  @override
  Widget build(BuildContext context) => FittedBox(fit: BoxFit.scaleDown, child: Text(teks, maxLines: 1));
}
