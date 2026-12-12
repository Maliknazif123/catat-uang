// Halaman "Anggaran": batas belanja bulanan per kategori.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/ikon_kategori.dart';
import '../../kategori/data/kategori_repository.dart';
import '../data/anggaran_repository.dart';

class AnggaranPage extends ConsumerWidget {
  const AnggaranPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(statusAnggaranProvider);
    final anggaran = ref.watch(semuaAnggaranProvider).value ?? const {};
    final semua = ref.watch(semuaKategoriProvider).value ?? const <KategoriData>[];
    final tanpaAnggaran = semua
        .where((k) => k.jenis == JenisTransaksi.pengeluaran && !anggaran.containsKey(k.id))
        .toList();
    final totalBatas = status.fold<int>(0, (a, s) => a + s.batas);
    final totalTerpakai = status.fold<int>(0, (a, s) => a + s.terpakai);
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Anggaran')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          if (status.isNotEmpty) ...[
            _KartuTotal(batas: totalBatas, terpakai: totalTerpakai),
            const SizedBox(height: 20),
            Text('Per kategori', style: tema.textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final s in status) ...[
              KartuAnggaran(status: s, onTap: () => bukaFormAnggaran(context, s.kategori, s.batas)),
              const SizedBox(height: 10),
            ],
          ] else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(Icons.savings_outlined, size: 48, color: tema.colorScheme.primary),
                    const SizedBox(height: 12),
                    Text('Belum ada anggaran', style: tema.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    const Text(
                      'Tentukan batas belanja per bulan untuk kategori di bawah. '
                      'Aplikasi akan memberi peringatan kalau hampir habis.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          if (tanpaAnggaran.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text('Tambah anggaran', style: tema.textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  for (final k in tanpaAnggaran)
                    ListTile(
                      leading: IkonKategori(kategori: k),
                      title: Text(k.nama),
                      trailing: const Icon(Icons.add_circle_outline),
                      onTap: () => bukaFormAnggaran(context, k, null),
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

class _KartuTotal extends StatelessWidget {
  const _KartuTotal({required this.batas, required this.terpakai});
  final int batas;
  final int terpakai;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final persen = batas == 0 ? 0.0 : terpakai / batas;
    final sisa = batas - terpakai;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sisa anggaran ${bulanTahun(bulanIni())}', style: tema.textTheme.labelLarge),
            const SizedBox(height: 4),
            Text(
              rupiah(sisa),
              style: tema.textTheme.headlineMedium?.copyWith(color: sisa < 0 ? context.warnaKeluar : null),
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(value: persen.clamp(0, 1), color: warnaLevel(context, persen)),
            const SizedBox(height: 8),
            Text('Terpakai ${rupiah(terpakai)} dari ${rupiah(batas)}', style: tema.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

/// Warna progres: hijau (aman), oranye (hampir habis), merah (lewat batas).
Color warnaLevel(BuildContext context, double persen) {
  if (persen >= 1) return context.warnaKeluar;
  if (persen >= batasHampirHabis) return Colors.orange.shade700;
  return Theme.of(context).colorScheme.primary;
}

class KartuAnggaran extends StatelessWidget {
  const KartuAnggaran({super.key, required this.status, this.onTap});
  final StatusAnggaran status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = status;
    final tema = Theme.of(context);
    final warna = warnaLevel(context, s.persen);
    final keterangan = switch (s.level) {
      LevelAnggaran.terlampaui => 'Lewat ${rupiah(-s.sisa)}',
      LevelAnggaran.hampirHabis => 'Hampir habis · sisa ${rupiah(s.sisa)}',
      LevelAnggaran.aman => 'Sisa ${rupiah(s.sisa)}',
    };
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  IkonKategori(kategori: s.kategori),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.kategori.nama, style: tema.textTheme.titleMedium),
                        Text(keterangan, style: tema.textTheme.bodySmall?.copyWith(color: warna)),
                      ],
                    ),
                  ),
                  Text('${(s.persen * 100).round()}%', style: tema.textTheme.titleMedium?.copyWith(color: warna)),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(value: s.persen.clamp(0, 1), color: warna),
              const SizedBox(height: 6),
              // Wrap: kalau huruf HP besar, teks kanan turun ke baris berikutnya.
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  children: [
                    Text(rupiah(s.terpakai), style: tema.textTheme.bodySmall),
                    Text('dari ${rupiah(s.batas)}', style: tema.textTheme.bodySmall),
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

Future<void> bukaFormAnggaran(BuildContext context, KategoriData k, int? batasSekarang) {
  return showDialog<void>(
    context: context,
    builder: (_) => _FormAnggaranDialog(kategori: k, batas: batasSekarang),
  );
}

class _FormAnggaranDialog extends ConsumerStatefulWidget {
  const _FormAnggaranDialog({required this.kategori, this.batas});
  final KategoriData kategori;
  final int? batas;

  @override
  ConsumerState<_FormAnggaranDialog> createState() => _FormAnggaranDialogState();
}

class _FormAnggaranDialogState extends ConsumerState<_FormAnggaranDialog> {
  late final _nominal = TextEditingController(text: widget.batas == null ? '' : angka(widget.batas!));
  String? _error;

  @override
  void dispose() {
    _nominal.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    final n = bacaNominal(_nominal.text);
    if (n == null || n <= 0) {
      setState(() => _error = 'Isi batas per bulan');
      return;
    }
    await ref.read(anggaranRepositoryProvider).simpan(widget.kategori.id, n);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _hapus() async {
    await ref.read(anggaranRepositoryProvider).hapus(widget.kategori.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Anggaran ${widget.kategori.nama}'),
      content: TextField(
        controller: _nominal,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [PemisahRibuanFormatter()],
        decoration: InputDecoration(labelText: 'Batas per bulan', prefixText: 'Rp ', errorText: _error),
        onSubmitted: (_) => _simpan(),
      ),
      actions: [
        if (widget.batas != null) TextButton(onPressed: _hapus, child: const Text('Hapus')),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        FilledButton(
          onPressed: _simpan,
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
