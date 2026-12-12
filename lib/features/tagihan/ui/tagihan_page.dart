// Halaman "Tagihan": daftar tagihan & cicilan, urut dari jatuh tempo terdekat.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/widgets/ikon_kategori.dart';
import '../../../core/widgets/koko.dart';
import '../../../core/widgets/kosong.dart';
import '../../../core/widgets/rayakan.dart';
import '../../kategori/data/kategori_repository.dart';
import '../data/tagihan_repository.dart';
import '../domain/jadwal.dart';
import 'form_tagihan_page.dart';

class TagihanPage extends ConsumerWidget {
  const TagihanPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aktif = ref.watch(tagihanAktifProvider);
    final selesai = ref.watch(tagihanSelesaiProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(title: const Text('Tagihan & Cicilan')),
      body: aktif.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Gagal memuat: $e')),
        data: (daftar) {
          if (daftar.isEmpty && selesai.isEmpty) {
            return const Kosong(
              ekspresi: EkspresiKoko.senang,
              judul: 'Belum ada tagihan, aman!',
              keterangan:
                  'Tambahkan tagihan rutin (listrik, internet) atau cicilan. '
                  'Koko akan mengingatkan sebelum jatuh tempo.',
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
            children: [
              for (final t in daftar) ...[KartuTagihan(tagihan: t), const SizedBox(height: 12)],
              if (selesai.isNotEmpty)
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Text('Selesai / lunas (${selesai.length})'),
                  children: [
                    for (final t in selesai)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.check_circle_outline),
                        title: Text(t.nama),
                        subtitle: Text(rupiah(t.nominal)),
                        onTap: () => bukaFormTagihan(context, awal: t),
                      ),
                  ],
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => bukaFormTagihan(context),
        icon: const Icon(Icons.add),
        label: const Text('Tagihan'),
      ),
    );
  }
}

/// Kartu satu tagihan, lengkap dengan tombol "Sudah bayar".
class KartuTagihan extends ConsumerWidget {
  const KartuTagihan({super.key, required this.tagihan});
  final TagihanData tagihan;

  Future<void> _bayar(BuildContext context, WidgetRef ref) async {
    final t = tagihan;
    final yakin = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Bayar ${t.nama}?'),
        content: Text('Pengeluaran ${rupiah(t.nominal)} akan dicatat hari ini.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Sudah bayar')),
        ],
      ),
    );
    if (yakin != true || !context.mounted) return;

    final repo = ref.read(tagihanRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final hasil = await repo.bayar(t);
    if (context.mounted) {
      rayakan(
        context,
        teks: hasil.lunas && t.tenorTotal != null ? 'Lunas! 🎉' : 'Sudah dibayar ✅',
        meriah: hasil.lunas && t.tenorTotal != null,
      );
    }
    final pesan = hasil.lunas
        ? (t.tenorTotal != null ? 'Yeay, ${t.nama} lunas! 🎉' : '${t.nama} beres ✅')
        : 'Beres! Berikutnya ${tanggalPendek(hasil.sesudah.jatuhTempo)} ✅';
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(pesan),
          action: SnackBarAction(label: 'Batalkan', onPressed: () => repo.batalkanBayar(hasil)),
          // Tetap hilang sendiri walau ada tombol Batalkan.
          duration: const Duration(seconds: 4),
          persist: false,
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = tagihan;
    final tema = Theme.of(context);
    final k = ref.watch(petaKategoriProvider)[t.kategoriId];
    final sisa = sisaHari(t.jatuhTempo);
    final mendesak = sisa <= 3;
    final warnaStatus = sisa < 0
        ? tema.colorScheme.error
        : mendesak
        ? Colors.orange.shade700
        : tema.colorScheme.onSurfaceVariant;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => bukaFormTagihan(context, awal: t),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (k != null) IkonKategori(kategori: k) else const CircleAvatar(child: Icon(Icons.receipt)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.nama, style: tema.textTheme.titleMedium),
                        Text(
                          '${tanggalPendek(t.jatuhTempo)} · ${labelPerulangan(t.perulangan)}',
                          style: tema.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Text(rupiah(t.nominal), style: tema.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                ],
              ),
              if (t.tenorTotal != null) ...[
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: t.tenorDibayar / t.tenorTotal!,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                ),
                const SizedBox(height: 4),
                Text(
                  'Sudah bayar ${t.tenorDibayar} dari ${t.tenorTotal} · sisa ${t.tenorTotal! - t.tenorDibayar}x',
                  style: tema.textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(sisa < 0 ? Icons.warning_amber : Icons.schedule, size: 18, color: warnaStatus),
                        const SizedBox(width: 4),
                        Text(labelSisaHari(sisa), style: tema.textTheme.labelLarge?.copyWith(color: warnaStatus)),
                      ],
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => _bayar(context, ref),
                      icon: const Icon(Icons.check),
                      label: const Text('Sudah bayar'),
                    ),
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
