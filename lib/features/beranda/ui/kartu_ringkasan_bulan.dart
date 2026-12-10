// Kartu "Ringkasan bulan lalu" yang muncul di beranda pada tanggal 1-7.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/theme/app_theme.dart';
import '../../kategori/data/kategori_repository.dart';
import '../../pengaturan/data/pengaturan_repository.dart';
import '../../transaksi/data/transaksi_repository.dart';
import '../domain/statistik.dart';

/// Kartu hanya tampil di minggu pertama bulan baru.
const hariTampilRingkasan = 7;

String kunciBulan(DateTime b) => '${b.year}-${b.month.toString().padLeft(2, '0')}';

class KartuRingkasanBulan extends ConsumerWidget {
  const KartuRingkasanBulan({super.key, required this.sekarang});
  final DateTime sekarang;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (sekarang.day > hariTampilRingkasan) return const SizedBox.shrink();
    final bulanLalu = DateTime(sekarang.year, sekarang.month - 1);
    final duaBulanLalu = DateTime(sekarang.year, sekarang.month - 2);
    final ditutup = ref.watch(ringkasanDitutupProvider).value;
    if (ditutup == kunciBulan(bulanLalu)) return const SizedBox.shrink();

    final data = ref.watch(transaksiBulanProvider(bulanLalu)).value;
    final sebelumnya = ref.watch(transaksiBulanProvider(duaBulanLalu)).value;
    if (data == null || data.isEmpty) return const SizedBox.shrink();

    final r = hitungRingkasanBulanan(
      bulan: bulanLalu,
      transaksiBulan: data,
      transaksiBulanSebelumnya: sebelumnya ?? const [],
    );
    final kategori = r.kategoriTerbesarId == null ? null : ref.watch(petaKategoriProvider)[r.kategoriTerbesarId];
    final tema = Theme.of(context);
    final p = r.perubahanPersen;

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 8, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('📊 ', style: TextStyle(fontSize: 20)),
                  Expanded(child: Text('Ringkasan ${bulanTahun(bulanLalu)}', style: tema.textTheme.titleMedium)),
                  IconButton(
                    tooltip: 'Tutup',
                    icon: const Icon(Icons.close),
                    onPressed: () => ref
                        .read(pengaturanRepositoryProvider)
                        .simpan(PengaturanRepository.kunciRingkasanDitutup, kunciBulan(bulanLalu)),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          const TextSpan(text: 'Keluar '),
                          TextSpan(
                            text: rupiah(r.pengeluaran),
                            style: TextStyle(color: context.warnaKeluar, fontWeight: FontWeight.w700),
                          ),
                          const TextSpan(text: ' · Masuk '),
                          TextSpan(
                            text: rupiah(r.pemasukan),
                            style: TextStyle(color: context.warnaMasuk, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    if (kategori != null) ...[
                      const SizedBox(height: 6),
                      Text('Paling banyak untuk ${kategori.nama} (${rupiah(r.kategoriTerbesarTotal)})'),
                    ],
                    if (p != null && p != 0) ...[
                      const SizedBox(height: 6),
                      Text(
                        p < 0
                            ? '${-p}% lebih hemat dari ${bulanTahun(duaBulanLalu)} 👏'
                            : '$p% lebih boros dari ${bulanTahun(duaBulanLalu)}',
                        style: tema.textTheme.bodyMedium?.copyWith(
                          color: p < 0 ? context.warnaMasuk : context.warnaKeluar,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
