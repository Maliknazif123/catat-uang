import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/widgets/ikon_kategori.dart';
import '../data/kategori_repository.dart';
import 'form_kategori_dialog.dart';

/// Halaman untuk melihat, menambah, mengubah, dan menghapus kategori.
class KelolaKategoriPage extends ConsumerWidget {
  const KelolaKategoriPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Kategori'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Pengeluaran'),
              Tab(text: 'Pemasukan'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _DaftarKategori(jenis: JenisTransaksi.pengeluaran),
            _DaftarKategori(jenis: JenisTransaksi.pemasukan),
          ],
        ),
        floatingActionButton: Builder(
          builder: (context) => FloatingActionButton.extended(
            heroTag: null,
            onPressed: () {
              final tab = DefaultTabController.of(context).index;
              bukaFormKategori(context, jenis: JenisTransaksi.values[tab]);
            },
            icon: const Icon(Icons.add),
            label: const Text('Kategori'),
          ),
        ),
      ),
    );
  }
}

class _DaftarKategori extends ConsumerWidget {
  const _DaftarKategori({required this.jenis});
  final JenisTransaksi jenis;

  Future<void> _hapus(BuildContext context, WidgetRef ref, KategoriData k) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Hapus "${k.nama}"?'),
        content: const Text('Catatan dan tagihan dengan kategori ini akan dipindah ke "Lainnya".'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (yakin == true) await ref.read(kategoriRepositoryProvider).hapus(k);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final semua = ref.watch(semuaKategoriProvider).value ?? const [];
    final daftar = semua.where((k) => k.jenis == jenis).toList();
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: daftar.length,
      itemBuilder: (context, i) {
        final k = daftar[i];
        return ListTile(
          leading: IkonKategori(kategori: k),
          title: Text(k.nama),
          subtitle: k.bawaan ? const Text('Bawaan') : null,
          onTap: () => bukaFormKategori(context, jenis: jenis, awal: k),
          trailing: k.bawaan
              ? null
              : IconButton(
                  tooltip: 'Hapus',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _hapus(context, ref, k),
                ),
        );
      },
    );
  }
}
