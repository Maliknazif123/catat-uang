// Halaman "Beranda": ringkasan bulan ini dan tagihan terdekat.
// (Grafik akan ditambahkan di tahap berikutnya.)

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/theme/app_theme.dart';
import '../../tagihan/data/tagihan_repository.dart';
import '../../tagihan/ui/tagihan_page.dart';
import '../../transaksi/data/transaksi_repository.dart';
import '../../transaksi/ui/form_transaksi_sheet.dart';

class BerandaPage extends ConsumerWidget {
  const BerandaPage({super.key, this.keTagihan});

  /// Dipanggil saat "Lihat semua" tagihan ditekan.
  final VoidCallback? keTagihan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = DateTime.now();
    final bulanIni = DateTime(s.year, s.month);
    final ringkasan = hitungRingkasan(ref.watch(transaksiBulanProvider(bulanIni)).value ?? const []);
    final tagihan = ref.watch(tagihanAktifProvider).value ?? const [];
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Catat Uang')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
        children: [
          Card(
            color: tema.colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Sisa uang ${bulanTahun(bulanIni)}',
                      style: tema.textTheme.titleSmall
                          ?.copyWith(color: tema.colorScheme.onPrimaryContainer)),
                  const SizedBox(height: 4),
                  FittedBox(
                    child: Text(rupiah(ringkasan.saldo),
                        style: tema.textTheme.headlineLarge?.copyWith(
                          color: tema.colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                        )),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _Total(ikon: Icons.arrow_downward, label: 'Masuk', nilai: ringkasan.pemasukan, warna: context.warnaMasuk),
                      const SizedBox(width: 12),
                      _Total(ikon: Icons.arrow_upward, label: 'Keluar', nilai: ringkasan.pengeluaran, warna: context.warnaKeluar),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: Text('Tagihan terdekat', style: tema.textTheme.titleMedium)),
              if (tagihan.isNotEmpty)
                TextButton(onPressed: keTagihan, child: const Text('Lihat semua')),
            ],
          ),
          const SizedBox(height: 8),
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
              const SizedBox(height: 12),
            ],
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah catatan',
        onPressed: () => bukaFormTransaksi(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.ikon, required this.label, required this.nilai, required this.warna});
  final IconData ikon;
  final String label;
  final int nilai;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: tema.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(ikon, color: warna, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: tema.textTheme.labelMedium),
                  FittedBox(
                    child: Text(rupiah(nilai),
                        style: tema.textTheme.titleSmall?.copyWith(color: warna, fontWeight: FontWeight.w600)),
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
