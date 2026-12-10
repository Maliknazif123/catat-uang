// Halaman "Beranda": saldo bulan ini, peringatan anggaran, grafik, dan
// tagihan terdekat.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/theme/app_theme.dart';
import '../../anggaran/data/anggaran_repository.dart';
import '../../anggaran/ui/anggaran_page.dart';
import '../../pengaturan/data/pengaturan_repository.dart';
import '../../tagihan/data/tagihan_repository.dart';
import '../../tagihan/ui/tagihan_page.dart';
import '../../transaksi/data/transaksi_repository.dart';
import '../../transaksi/ui/form_transaksi_sheet.dart';
import 'grafik.dart';
import 'kartu_ringkasan_bulan.dart';

class BerandaPage extends ConsumerWidget {
  const BerandaPage({super.key, this.keTagihan, this.keAnggaran});

  final VoidCallback? keTagihan;
  final VoidCallback? keAnggaran;

  static String _sapaan(DateTime s) {
    if (s.hour < 11) return 'Selamat pagi';
    if (s.hour < 15) return 'Selamat siang';
    if (s.hour < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sekarang = DateTime.now();
    final bulan = bulanIni();
    final transaksi = ref.watch(transaksiBulanProvider(bulan)).value ?? const [];
    final tagihan = ref.watch(tagihanAktifProvider).value ?? const [];
    final peringatan = ref
        .watch(statusAnggaranProvider)
        .where((s) => s.level != LevelAnggaran.aman)
        .toList();
    final tema = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          children: [
            Text('${_sapaan(sekarang)} 👋', style: tema.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            Text(tanggalPanjang(sekarang),
                style: tema.textTheme.bodyMedium?.copyWith(color: tema.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 16),
            KartuSaldo(ringkasan: hitungRingkasan(transaksi), bulan: bulan),
            KartuRingkasanBulan(sekarang: sekarang),
            if (peringatan.isNotEmpty) ...[
              const SizedBox(height: 16),
              _Judul('Perhatikan anggaran', aksi: 'Lihat', onAksi: keAnggaran),
              for (final s in peringatan.take(2)) ...[
                KartuAnggaran(status: s, onTap: keAnggaran),
                const SizedBox(height: 10),
              ],
            ],
            const SizedBox(height: 16),
            const _Judul('Pengeluaran per kategori'),
            GrafikKategori(transaksi: transaksi),
            const SizedBox(height: 16),
            const _Judul('Pengeluaran per minggu'),
            GrafikMingguan(transaksi: transaksi, bulan: bulan),
            const SizedBox(height: 16),
            _Judul('Tagihan terdekat', aksi: tagihan.isEmpty ? null : 'Lihat semua', onAksi: keTagihan),
            if (tagihan.isEmpty)
              const Card(
                child: ListTile(
                  leading: Icon(Icons.check_circle_outline),
                  title: Text('Tidak ada tagihan aktif'),
                ),
              )
            else
              for (final t in tagihan.take(3)) ...[
                KartuTagihan(tagihan: t),
                const SizedBox(height: 10),
              ],
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah catatan',
        onPressed: () => bukaFormTransaksi(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _Judul extends StatelessWidget {
  const _Judul(this.teks, {this.aksi, this.onAksi});
  final String teks;
  final String? aksi;
  final VoidCallback? onAksi;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SizedBox(
        height: 36,
        child: Row(
          children: [
            Expanded(child: Text(teks, style: Theme.of(context).textTheme.titleMedium)),
            if (aksi != null) TextButton(onPressed: onAksi, child: Text(aksi!)),
          ],
        ),
      ),
    );
  }
}

/// Kartu gradasi berisi sisa uang bulan ini.
class KartuSaldo extends ConsumerWidget {
  const KartuSaldo({super.key, required this.ringkasan, required this.bulan});
  final Ringkasan ringkasan;
  final DateTime bulan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sembunyi = ref.watch(sembunyikanSaldoProvider).value ?? false;
    final tema = Theme.of(context);
    String tampil(int n) => sembunyi ? 'Rp •••••••' : rupiah(n);
    const putih = Colors.white;

    return Container(
      decoration: BoxDecoration(
        gradient: gradasiSaldo,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: warnaUtama.withValues(alpha: 0.3),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Sisa uang ${bulanTahun(bulan)}',
                    style: tema.textTheme.labelLarge?.copyWith(color: putih.withValues(alpha: 0.9))),
              ),
              IconButton(
                tooltip: sembunyi ? 'Tampilkan nominal' : 'Sembunyikan nominal',
                color: putih,
                icon: Icon(sembunyi ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                onPressed: () => ref
                    .read(pengaturanRepositoryProvider)
                    .simpan(PengaturanRepository.kunciSembunyikanSaldo, '${!sembunyi}'),
              ),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              tampil(ringkasan.saldo),
              style: tema.textTheme.displaySmall?.copyWith(color: putih, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Row(
              children: [
                _Pil(ikon: Icons.south_west_rounded, label: 'Masuk', nilai: tampil(ringkasan.pemasukan)),
                const SizedBox(width: 10),
                _Pil(ikon: Icons.north_east_rounded, label: 'Keluar', nilai: tampil(ringkasan.pengeluaran)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Pil extends StatelessWidget {
  const _Pil({required this.ikon, required this.label, required this.nilai});
  final IconData ikon;
  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    const putih = Colors.white;
    final tema = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: putih.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: putih.withValues(alpha: 0.2), shape: BoxShape.circle),
              child: Icon(ikon, color: putih, size: 16),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: tema.textTheme.labelSmall?.copyWith(color: putih.withValues(alpha: 0.85))),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(nilai,
                        style: tema.textTheme.titleSmall?.copyWith(color: putih, fontWeight: FontWeight.w700)),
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
