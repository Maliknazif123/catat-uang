// Halaman "Catatan": daftar pemasukan & pengeluaran per bulan.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/ikon_kategori.dart';
import '../../../core/widgets/kosong.dart';
import '../../kategori/data/kategori_repository.dart';
import '../data/transaksi_repository.dart';
import 'cari_catatan_page.dart';
import 'form_transaksi_sheet.dart';

/// Bulan yang sedang dilihat di halaman Catatan.
final bulanDipilihProvider = NotifierProvider<BulanDipilih, DateTime>(
  BulanDipilih.new,
);

class BulanDipilih extends Notifier<DateTime> {
  @override
  DateTime build() {
    final s = DateTime.now();
    return DateTime(s.year, s.month);
  }

  void geser(int jumlahBulan) =>
      state = DateTime(state.year, state.month + jumlahBulan);
}

class CatatanPage extends ConsumerWidget {
  const CatatanPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bulan = ref.watch(bulanDipilihProvider);
    final data = ref.watch(transaksiBulanProvider(bulan));
    final peta = ref.watch(petaKategoriProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catatan'),
        actions: [
          IconButton(
            tooltip: 'Cari catatan',
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const CariCatatanPage())),
          ),
        ],
      ),
      body: Column(
        children: [
          _PemilihBulan(bulan: bulan),
          Expanded(
            child: data.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Gagal memuat: $e')),
              data: (daftar) {
                if (daftar.isEmpty) {
                  return const Kosong(
                    ikon: Icons.edit_note,
                    judul: 'Belum ada catatan bulan ini',
                    keterangan: 'Tekan tombol + untuk mencatat pemasukan atau pengeluaran.',
                  );
                }
                return _DaftarCatatan(daftar: daftar, peta: peta);
              },
            ),
          ),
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

class _PemilihBulan extends ConsumerWidget {
  const _PemilihBulan({required this.bulan});
  final DateTime bulan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ringkasan = hitungRingkasan(
      ref.watch(transaksiBulanProvider(bulan)).value ?? const [],
    );
    final notifier = ref.read(bulanDipilihProvider.notifier);
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: 'Bulan sebelumnya',
                    onPressed: () => notifier.geser(-1),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Text(
                      bulanTahun(bulan),
                      textAlign: TextAlign.center,
                      style: tema.textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Bulan berikutnya',
                    onPressed: () => notifier.geser(1),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              Row(
                children: [
                  _Angka(
                    label: 'Masuk',
                    nilai: ringkasan.pemasukan,
                    warna: context.warnaMasuk,
                  ),
                  _Angka(
                    label: 'Keluar',
                    nilai: ringkasan.pengeluaran,
                    warna: context.warnaKeluar,
                  ),
                  _Angka(
                    label: 'Sisa',
                    nilai: ringkasan.saldo,
                    warna: tema.colorScheme.onSurface,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Angka extends StatelessWidget {
  const _Angka({required this.label, required this.nilai, required this.warna});
  final String label;
  final int nilai;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(label, style: tema.textTheme.labelMedium),
          FittedBox(
            child: Text(
              rupiah(nilai),
              style: tema.textTheme.titleSmall?.copyWith(
                color: warna,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DaftarCatatan extends ConsumerWidget {
  const _DaftarCatatan({required this.daftar, required this.peta});
  final List<TransaksiData> daftar;
  final Map<int, KategoriData> peta;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Susun baris: judul tanggal, lalu catatan-catatan pada tanggal itu.
    final baris = <Object>[];
    DateTime? hariSebelumnya;
    for (final t in daftar) {
      final hari = hariSaja(t.tanggal);
      if (hari != hariSebelumnya) {
        baris.add(hari);
        hariSebelumnya = hari;
      }
      baris.add(t);
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: baris.length,
      itemBuilder: (context, i) {
        final item = baris[i];
        if (item is DateTime) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              labelHari(item),
              style: Theme.of(context).textTheme.labelLarge,
            ),
          );
        }
        final t = item as TransaksiData;
        return BarisCatatan(transaksi: t, kategori: peta[t.kategoriId]);
      },
    );
  }
}

/// Satu baris catatan. Ketuk untuk mengubah, geser ke kiri untuk menghapus.
class BarisCatatan extends ConsumerWidget {
  const BarisCatatan({
    super.key,
    required this.transaksi,
    required this.kategori,
    this.tampilkanTanggal = false,
  });
  final TransaksiData transaksi;
  final KategoriData? kategori;

  /// Tampilkan tanggal di bawah nama (dipakai di hasil pencarian).
  final bool tampilkanTanggal;

  Widget? _subjudul(TransaksiData t) {
    final bagian = [
      if (tampilkanTanggal) tanggalPendek(t.tanggal),
      if (t.catatan.isNotEmpty) t.catatan,
    ];
    if (bagian.isEmpty) return null;
    return Text(
      bagian.join(' · '),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = transaksi;
    final masuk = t.jenis == JenisTransaksi.pemasukan;
    final k = kategori;
    return Dismissible(
      key: ValueKey('transaksi-${t.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        color: Theme.of(context).colorScheme.errorContainer,
        child: Icon(
          Icons.delete,
          color: Theme.of(context).colorScheme.onErrorContainer,
        ),
      ),
      onDismissed: (_) async {
        final repo = ref.read(transaksiRepositoryProvider);
        final messenger = ScaffoldMessenger.of(context);
        await repo.hapus(t.id);
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: const Text('Catatan dihapus'),
              action: SnackBarAction(
                label: 'Batalkan',
                onPressed: () => repo.kembalikan(t),
              ),
            ),
          );
      },
      child: ListTile(
        leading: k == null
            ? const CircleAvatar(child: Icon(Icons.category))
            : IkonKategori(kategori: k),
        title: Text(k?.nama ?? 'Tanpa kategori'),
        subtitle: _subjudul(t),
        trailing: Text(
          '${masuk ? '+' : '-'}${rupiah(t.nominal)}',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: masuk ? context.warnaMasuk : context.warnaKeluar,
            fontWeight: FontWeight.w600,
          ),
        ),
        onTap: () => bukaFormTransaksi(context, awal: t),
      ),
    );
  }
}
