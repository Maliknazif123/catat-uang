// Halaman "Rekap": grafik donat dan daftar lengkap per kategori,
// dengan persen dan nominal, untuk bulan yang dipilih.

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/widgets/ikon_kategori.dart';
import '../../../core/widgets/koko.dart';
import '../../kategori/data/kategori_repository.dart';
import '../../transaksi/data/transaksi_repository.dart';
import '../domain/statistik.dart';

class RekapPage extends ConsumerStatefulWidget {
  const RekapPage({super.key});

  @override
  ConsumerState<RekapPage> createState() => _RekapPageState();
}

class _RekapPageState extends ConsumerState<RekapPage> {
  late DateTime _bulan = DateTime(DateTime.now().year, DateTime.now().month);
  JenisTransaksi _jenis = JenisTransaksi.pengeluaran;

  @override
  Widget build(BuildContext context) {
    final transaksi = ref.watch(transaksiBulanProvider(_bulan)).value ?? const <TransaksiData>[];
    final peta = ref.watch(petaKategoriProvider);
    final data = totalPerKategori(transaksi, _jenis);
    final total = data.fold<int>(0, (a, e) => a + e.total);
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Rekap')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Bulan sebelumnya',
                onPressed: () => setState(() => _bulan = DateTime(_bulan.year, _bulan.month - 1)),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(bulanTahun(_bulan), textAlign: TextAlign.center, style: tema.textTheme.titleMedium),
              ),
              IconButton(
                tooltip: 'Bulan berikutnya',
                onPressed: () => setState(() => _bulan = DateTime(_bulan.year, _bulan.month + 1)),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SegmentedButton<JenisTransaksi>(
            segments: const [
              ButtonSegment(value: JenisTransaksi.pengeluaran, label: Text('Pengeluaran')),
              ButtonSegment(value: JenisTransaksi.pemasukan, label: Text('Pemasukan')),
            ],
            selected: {_jenis},
            onSelectionChanged: (s) => setState(() => _jenis = s.first),
          ),
          const SizedBox(height: 16),
          if (total == 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Column(
                children: [
                  const Koko(ukuran: 88),
                  const SizedBox(height: 12),
                  Text(
                    'Belum ada ${_jenis == JenisTransaksi.pengeluaran ? 'pengeluaran' : 'pemasukan'} di bulan ini',
                    style: tema.textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: SizedBox(
                  height: 220,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          sectionsSpace: 3,
                          centerSpaceRadius: 70,
                          startDegreeOffset: -90,
                          sections: [
                            for (final e in data)
                              PieChartSectionData(
                                value: e.total.toDouble(),
                                color: Color(peta[e.kategoriId]?.warna ?? 0xFF9E9E9E),
                                radius: 30,
                                showTitle: false,
                              ),
                          ],
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Total', style: tema.textTheme.labelMedium),
                          Text(ringkas(total), style: tema.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  for (final e in data)
                    _BarisRekap(
                      kategori: peta[e.kategoriId],
                      total: e.total,
                      persen: e.total * 100 / total,
                      jumlahCatatan: transaksi.where((t) => t.jenis == _jenis && t.kategoriId == e.kategoriId).length,
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BarisRekap extends StatelessWidget {
  const _BarisRekap({required this.kategori, required this.total, required this.persen, required this.jumlahCatatan});

  final KategoriData? kategori;
  final int total;
  final double persen;
  final int jumlahCatatan;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final k = kategori;
    final warna = Color(k?.warna ?? 0xFF9E9E9E);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Column(
        children: [
          Row(
            children: [
              if (k != null) IkonKategori(kategori: k, ukuran: 36),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(k?.nama ?? '?', style: tema.textTheme.titleSmall),
                    Text('$jumlahCatatan catatan', style: tema.textTheme.bodySmall),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(rupiah(total), style: tema.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                    decoration: BoxDecoration(color: warna, borderRadius: BorderRadius.circular(8)),
                    child: Text(
                      '${persen < 1 ? '<1' : persen.round()}%',
                      style: tema.textTheme.labelSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: persen / 100,
            color: warna,
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
        ],
      ),
    );
  }
}
