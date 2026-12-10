// Halaman pencarian catatan (semua bulan).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/widgets/kosong.dart';
import '../../kategori/data/kategori_repository.dart';
import '../data/transaksi_repository.dart';
import 'catatan_page.dart';

/// Kata yang sedang dicari.
final kataCariProvider = NotifierProvider.autoDispose<KataCari, String>(
  KataCari.new,
);

class KataCari extends Notifier<String> {
  @override
  String build() => '';
  void ubah(String kata) => state = kata;
}

final hasilCariProvider = StreamProvider.autoDispose<List<TransaksiData>>((
  ref,
) {
  final kata = ref.watch(kataCariProvider);
  return ref.watch(transaksiRepositoryProvider).cari(kata);
});

class CariCatatanPage extends ConsumerWidget {
  const CariCatatanPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kata = ref.watch(kataCariProvider);
    final hasil = ref.watch(hasilCariProvider).value ?? const <TransaksiData>[];
    final peta = ref.watch(petaKategoriProvider);
    final ringkasan = hitungRingkasan(hasil);
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          key: const Key('input-cari'),
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'Cari catatan atau kategori',
            filled: false,
            border: InputBorder.none,
            focusedBorder: InputBorder.none,
          ),
          onChanged: ref.read(kataCariProvider.notifier).ubah,
        ),
      ),
      body: kata.trim().isEmpty
          ? const Kosong(
              ikon: Icons.search,
              judul: 'Cari catatan',
              keterangan: 'Contoh: "bensin", "kopi", atau nama kategori seperti "Makan".',
            )
          : hasil.isEmpty
          ? Kosong(
              ikon: Icons.search_off,
              judul: 'Tidak ada hasil untuk "$kata"',
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Text(
                    '${hasil.length} catatan · keluar ${rupiah(ringkasan.pengeluaran)}'
                    '${ringkasan.pemasukan > 0 ? ' · masuk ${rupiah(ringkasan.pemasukan)}' : ''}',
                    style: tema.textTheme.bodyMedium?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                for (final t in hasil)
                  BarisCatatan(
                    transaksi: t,
                    kategori: peta[t.kategoriId],
                    tampilkanTanggal: true,
                  ),
              ],
            ),
    );
  }
}
