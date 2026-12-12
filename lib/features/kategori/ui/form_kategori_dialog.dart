import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/widgets/ikon_kategori.dart';
import '../data/kategori_repository.dart';

/// Membuka dialog tambah/ubah kategori. Mengembalikan id kategori.
Future<int?> bukaFormKategori(BuildContext context, {required JenisTransaksi jenis, KategoriData? awal}) {
  return showDialog<int>(
    context: context,
    builder: (_) => _FormKategoriDialog(jenis: jenis, awal: awal),
  );
}

class _FormKategoriDialog extends ConsumerStatefulWidget {
  const _FormKategoriDialog({required this.jenis, this.awal});
  final JenisTransaksi jenis;
  final KategoriData? awal;

  @override
  ConsumerState<_FormKategoriDialog> createState() => _FormKategoriDialogState();
}

class _FormKategoriDialogState extends ConsumerState<_FormKategoriDialog> {
  late final _nama = TextEditingController(text: widget.awal?.nama ?? '');
  late String _ikon = widget.awal?.ikon ?? 'lainnya';
  // Kategori baru: pilih otomatis warna yang belum dipakai kategori lain.
  late int _warna =
      widget.awal?.warna ??
      warnaBelumDipakai(
        (ref.read(semuaKategoriProvider).value ?? const []).where((k) => k.jenis == widget.jenis).map((k) => k.warna),
      );
  String? _error;

  @override
  void dispose() {
    _nama.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    final nama = _nama.text.trim();
    if (nama.isEmpty) {
      setState(() => _error = 'Nama tidak boleh kosong');
      return;
    }
    final repo = ref.read(kategoriRepositoryProvider);
    final awal = widget.awal;
    int id;
    if (awal == null) {
      id = await repo.tambah(nama: nama, ikon: _ikon, warna: _warna, jenis: widget.jenis);
    } else {
      await repo.ubah(awal.copyWith(nama: nama, ikon: _ikon, warna: _warna));
      id = awal.id;
    }
    if (mounted) Navigator.of(context).pop(id);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return AlertDialog(
      title: Text(widget.awal == null ? 'Kategori baru' : 'Ubah kategori'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nama,
              autofocus: true,
              maxLength: 40,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: 'Nama', errorText: _error),
              onSubmitted: (_) => _simpan(),
            ),
            Text('Ikon', style: tema.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (final e in ikonKategori.entries)
                  IconButton(
                    tooltip: e.key,
                    isSelected: _ikon == e.key,
                    style: IconButton.styleFrom(
                      backgroundColor: _ikon == e.key ? Color(_warna).withValues(alpha: 0.2) : null,
                    ),
                    icon: Icon(e.value, color: _ikon == e.key ? Color(_warna) : null),
                    onPressed: () => setState(() => _ikon = e.key),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Warna', style: tema.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final w in warnaKategori)
                  InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => setState(() => _warna = w),
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: Color(w),
                      child: _warna == w ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        FilledButton(onPressed: _simpan, child: const Text('Simpan')),
      ],
    );
  }
}
