// Menu ekspor & backup di halaman "Lainnya".

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/cadangan_repository.dart';

class MenuCadangan extends ConsumerWidget {
  const MenuCadangan({super.key});

  void _pesan(BuildContext context, String teks) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _eksporCsv(BuildContext context, WidgetRef ref) async {
    try {
      final isi = await ref.read(cadanganRepositoryProvider).eksporCsv();
      final hasil = await FilePicker.saveFile(
        fileName: CadanganRepository.namaFileCsv(DateTime.now()),
        bytes: isi,
        mimeType: 'text/csv',
        dialogTitle: 'Simpan CSV',
      );
      if (hasil != null && context.mounted) _pesan(context, 'CSV tersimpan');
    } catch (e) {
      if (context.mounted) _pesan(context, 'Gagal ekspor: $e');
    }
  }

  Future<void> _backup(BuildContext context, WidgetRef ref) async {
    try {
      final isi = await ref.read(cadanganRepositoryProvider).buatBackup();
      final hasil = await FilePicker.saveFile(
        fileName: CadanganRepository.namaFileBackup(DateTime.now()),
        bytes: isi,
        dialogTitle: 'Simpan backup',
      );
      if (hasil != null && context.mounted) {
        _pesan(context, 'Backup tersimpan. Salin juga ke Google Drive supaya lebih aman.');
      }
    } catch (e) {
      if (context.mounted) _pesan(context, 'Gagal membuat backup: $e');
    }
  }

  Future<void> _pulihkan(BuildContext context, WidgetRef ref) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded),
        title: const Text('Pulihkan dari backup?'),
        content: const Text(
          'Semua data di HP ini akan DIGANTI dengan isi file backup. '
          'Kalau ragu, buat backup data sekarang dulu.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            child: const Text('Pilih file'),
          ),
        ],
      ),
    );
    if (yakin != true) return;
    try {
      final file = await FilePicker.pickFiles(dialogTitle: 'Pilih file backup');
      if (file.isEmpty) return;
      final isi = await file.first.xFile.readAsBytes();
      await ref.read(cadanganRepositoryProvider).pulihkan(isi);
      if (context.mounted) _pesan(context, 'Data berhasil dipulihkan');
    } on FormatException catch (e) {
      if (context.mounted) _pesan(context, e.message);
    } catch (e) {
      if (context.mounted) _pesan(context, 'Gagal memulihkan: $e');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.table_view_outlined),
          title: const Text('Ekspor ke CSV'),
          subtitle: const Text('Buka di Excel atau Google Sheets'),
          onTap: () => _eksporCsv(context, ref),
        ),
        // Versi demo di browser belum bisa backup ke file.
        if (!kIsWeb) ...[
          ListTile(
            leading: const Icon(Icons.backup_outlined),
            title: const Text('Buat backup'),
            subtitle: const Text('Simpan salinan semua data ke file'),
            onTap: () => _backup(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.settings_backup_restore),
            title: const Text('Pulihkan dari backup'),
            subtitle: const Text('Ganti data dengan isi file backup'),
            onTap: () => _pulihkan(context, ref),
          ),
        ],
      ],
    );
  }
}
