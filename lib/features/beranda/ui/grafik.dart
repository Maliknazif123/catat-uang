// Grafik di beranda: donat per kategori dan batang per minggu.

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format/rupiah.dart';
import '../../kategori/data/kategori_repository.dart';
import '../domain/statistik.dart';

/// Grafik donat: porsi pengeluaran tiap kategori bulan ini.
class GrafikKategori extends ConsumerWidget {
  const GrafikKategori({super.key, required this.transaksi});
  final List<TransaksiData> transaksi;

  /// Kategori kecil digabung jadi "Lainnya" supaya grafik tetap rapi.
  static const maksBagian = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final peta = ref.watch(petaKategoriProvider);
    final data = pengeluaranPerKategori(transaksi);
    final tema = Theme.of(context);
    final total = data.fold<int>(0, (a, e) => a + e.total);

    if (total == 0) {
      return const _KartuKosong(teks: 'Belum ada pengeluaran bulan ini');
    }

    final bagian = <({String nama, int total, Color warna})>[];
    for (final e in data.take(maksBagian)) {
      final k = peta[e.kategoriId];
      bagian.add((nama: k?.nama ?? '?', total: e.total, warna: Color(k?.warna ?? 0xFF9E9E9E)));
    }
    if (data.length > maksBagian) {
      final sisa = data.skip(maksBagian).fold<int>(0, (a, e) => a + e.total);
      bagian.add((nama: 'Lainnya', total: sisa, warna: tema.colorScheme.outline));
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox(
              width: 130,
              height: 130,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PieChart(
                    PieChartData(
                      sectionsSpace: 3,
                      centerSpaceRadius: 42,
                      startDegreeOffset: -90,
                      sections: [
                        for (final b in bagian)
                          PieChartSectionData(value: b.total.toDouble(), color: b.warna, radius: 20, showTitle: false),
                      ],
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Total', style: tema.textTheme.labelSmall),
                      Text(ringkas(total), style: tema.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                children: [
                  for (final b in bagian)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(color: b.warna, borderRadius: BorderRadius.circular(3)),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              b.nama,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tema.textTheme.bodyMedium,
                            ),
                          ),
                          Text('${(b.total * 100 / total).round()}%', style: tema.textTheme.labelLarge),
                        ],
                      ),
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

/// Grafik batang: pengeluaran tiap minggu dalam bulan ini.
class GrafikMingguan extends StatelessWidget {
  const GrafikMingguan({super.key, required this.transaksi, required this.bulan});
  final List<TransaksiData> transaksi;
  final DateTime bulan;

  @override
  Widget build(BuildContext context) {
    final data = pengeluaranPerMinggu(transaksi, bulan);
    final tema = Theme.of(context);
    final maks = data.fold<int>(0, (a, e) => e.total > a ? e.total : a);
    if (maks == 0) {
      return const _KartuKosong(teks: 'Grafik muncul setelah ada pengeluaran');
    }
    final sekarang = DateTime.now();
    final mingguIni = (sekarang.year == bulan.year && sekarang.month == bulan.month)
        ? ((sekarang.day - 1) ~/ 7).clamp(0, 4)
        : -1;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 20, 12, 8),
        child: SizedBox(
          height: 180,
          child: BarChart(
            BarChartData(
              maxY: maks * 1.2,
              alignment: BarChartAlignment.spaceAround,
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                drawVerticalLine: false,
                horizontalInterval: maks / 2,
                getDrawingHorizontalLine: (_) => FlLine(
                  color: tema.colorScheme.outlineVariant.withValues(alpha: 0.5),
                  strokeWidth: 1,
                  dashArray: [4, 4],
                ),
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                leftTitles: const AxisTitles(),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    getTitlesWidget: (nilai, meta) => SideTitleWidget(
                      meta: meta,
                      child: Text(data[nilai.toInt()].label, style: tema.textTheme.labelSmall),
                    ),
                  ),
                ),
              ),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => tema.colorScheme.inverseSurface,
                  getTooltipItem: (grup, _, rod, _) => BarTooltipItem(
                    rupiah(rod.toY.round()),
                    TextStyle(color: tema.colorScheme.onInverseSurface, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              barGroups: [
                for (var i = 0; i < data.length; i++)
                  BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: data[i].total.toDouble(),
                        width: 26,
                        color: i == mingguIni
                            ? tema.colorScheme.primary
                            : tema.colorScheme.primary.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _KartuKosong extends StatelessWidget {
  const _KartuKosong({required this.teks});
  final String teks;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
        child: Row(
          children: [
            Icon(Icons.insights_outlined, color: tema.colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(child: Text(teks, style: tema.textTheme.bodyMedium)),
          ],
        ),
      ),
    );
  }
}
