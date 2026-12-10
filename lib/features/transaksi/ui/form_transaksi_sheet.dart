// Lembar input catatan pemasukan/pengeluaran.
//
// Dibuat supaya cepat: tombol + (ketukan 1) -> ketik nominal -> pilih
// kategori (ketukan 2) -> Simpan (ketukan 3). Kategori terakhir yang
// dipakai sudah otomatis terpilih, jadi sering cukup 2 ketukan.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/widgets/ikon_kategori.dart';
import '../../anggaran/data/anggaran_repository.dart';
import '../../kategori/data/kategori_repository.dart';
import '../../kategori/ui/form_kategori_dialog.dart';
import '../../pengaturan/data/pengaturan_repository.dart';
import '../data/transaksi_repository.dart';

/// Membuka lembar input. Isi [awal] untuk mengubah catatan yang sudah ada.
Future<void> bukaFormTransaksi(BuildContext context, {TransaksiData? awal}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => FormTransaksiSheet(awal: awal),
  );
}

class FormTransaksiSheet extends ConsumerStatefulWidget {
  const FormTransaksiSheet({super.key, this.awal});
  final TransaksiData? awal;

  @override
  ConsumerState<FormTransaksiSheet> createState() => _FormTransaksiSheetState();
}

class _FormTransaksiSheetState extends ConsumerState<FormTransaksiSheet> {
  final _nominal = TextEditingController();
  final _catatan = TextEditingController();
  late JenisTransaksi _jenis;
  int? _kategoriId;
  late DateTime _tanggal;
  String? _pesanError;
  bool _menyimpan = false;

  bool get _modeUbah => widget.awal != null;

  @override
  void initState() {
    super.initState();
    final a = widget.awal;
    _jenis = a?.jenis ?? JenisTransaksi.pengeluaran;
    _tanggal = a?.tanggal ?? DateTime.now();
    if (a != null) {
      _nominal.text = angka(a.nominal);
      _catatan.text = a.catatan;
      _kategoriId = a.kategoriId;
    } else {
      _muatKategoriTerakhir();
    }
  }

  Future<void> _muatKategoriTerakhir() async {
    final nilai = await ref
        .read(pengaturanRepositoryProvider)
        .baca(PengaturanRepository.kunciKategoriTerakhir(_jenis));
    final id = int.tryParse(nilai ?? '');
    if (!mounted || id == null || _kategoriId != null) return;
    // Pastikan kategorinya masih ada dan jenisnya cocok.
    final peta = ref.read(petaKategoriProvider);
    if (peta[id]?.jenis == _jenis) setState(() => _kategoriId = id);
  }

  @override
  void dispose() {
    _nominal.dispose();
    _catatan.dispose();
    super.dispose();
  }

  void _gantiJenis(JenisTransaksi j) {
    if (j == _jenis) return;
    setState(() {
      _jenis = j;
      _kategoriId = null;
    });
    _muatKategoriTerakhir();
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (hasil != null) {
      // Simpan jam sekarang supaya urutan catatan di hari yang sama tetap rapi.
      final j = _modeUbah ? _tanggal : DateTime.now();
      setState(
        () => _tanggal = DateTime(
          hasil.year,
          hasil.month,
          hasil.day,
          j.hour,
          j.minute,
        ),
      );
    }
  }

  Future<void> _tambahKategori() async {
    final id = await bukaFormKategori(context, jenis: _jenis);
    if (id != null && mounted) setState(() => _kategoriId = id);
  }

  void _tambahNominal(int n) {
    final sekarang = bacaNominal(_nominal.text) ?? 0;
    final teks = angka(sekarang + n);
    setState(() {
      _nominal.value = TextEditingValue(
        text: teks,
        selection: TextSelection.collapsed(offset: teks.length),
      );
      _pesanError = null;
    });
  }

  /// Menghapus catatan yang sedang diubah, dengan tombol "Batalkan".
  Future<void> _hapus() async {
    final t = widget.awal!;
    final repo = ref.read(transaksiRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    await repo.hapus(t.id);
    if (mounted) Navigator.of(context).pop();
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
  }

  Future<void> _simpan() async {
    final nominal = bacaNominal(_nominal.text);
    if (nominal == null || nominal <= 0) {
      setState(() => _pesanError = 'Isi nominal dulu');
      return;
    }
    if (_kategoriId == null) {
      setState(() => _pesanError = 'Pilih kategori dulu');
      return;
    }
    setState(() => _menyimpan = true);
    final repo = ref.read(transaksiRepositoryProvider);
    final a = widget.awal;
    if (a == null) {
      await repo.tambah(
        jenis: _jenis,
        nominal: nominal,
        kategoriId: _kategoriId!,
        catatan: _catatan.text,
        tanggal: _tanggal,
      );
    } else {
      await repo.ubah(
        a.copyWith(
          jenis: _jenis,
          nominal: nominal,
          kategoriId: _kategoriId,
          catatan: _catatan.text.trim(),
          tanggal: _tanggal,
        ),
      );
    }
    await ref
        .read(pengaturanRepositoryProvider)
        .simpan(
          PengaturanRepository.kunciKategoriTerakhir(_jenis),
          '$_kategoriId',
        );
    if (!mounted) return;
    // Ambil yang dibutuhkan sebelum lembar ditutup.
    final messenger = ScaffoldMessenger.of(context);
    final anggaranRepo = ref.read(anggaranRepositoryProvider);
    Navigator.of(context).pop();
    if (_jenis == JenisTransaksi.pengeluaran) {
      await peringatkanAnggaran(
        messenger,
        anggaranRepo,
        kategoriId: _kategoriId!,
        bulan: DateTime(_tanggal.year, _tanggal.month),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final semua =
        ref.watch(semuaKategoriProvider).value ?? const <KategoriData>[];
    final daftar = semua.where((k) => k.jenis == _jenis).toList();

    return Padding(
      // Supaya isi lembar naik saat keyboard muncul.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _modeUbah ? 'Ubah catatan' : 'Catatan baru',
                    style: tema.textTheme.titleLarge,
                  ),
                ),
                if (_modeUbah)
                  TextButton.icon(
                    onPressed: _hapus,
                    style: TextButton.styleFrom(
                      foregroundColor: tema.colorScheme.error,
                    ),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Hapus'),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            SegmentedButton<JenisTransaksi>(
              segments: const [
                ButtonSegment(
                  value: JenisTransaksi.pengeluaran,
                  label: Text('Pengeluaran'),
                  icon: Icon(Icons.arrow_upward),
                ),
                ButtonSegment(
                  value: JenisTransaksi.pemasukan,
                  label: Text('Pemasukan'),
                  icon: Icon(Icons.arrow_downward),
                ),
              ],
              selected: {_jenis},
              onSelectionChanged: (s) => _gantiJenis(s.first),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('input-nominal'),
              controller: _nominal,
              autofocus: !_modeUbah,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: [PemisahRibuanFormatter()],
              style: tema.textTheme.headlineMedium,
              decoration: const InputDecoration(
                labelText: 'Nominal',
                prefixText: 'Rp ',
              ),
              onChanged: (_) {
                if (_pesanError != null) setState(() => _pesanError = null);
              },
              onSubmitted: (_) => _simpan(),
            ),
            const SizedBox(height: 8),
            // Tombol nominal cepat: setiap ketukan MENAMBAH nominal.
            // Contoh: 50rb lalu 20rb = Rp70.000.
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final n in nominalCepat)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        label: Text('+${labelNominalCepat(n)}'),
                        onPressed: () => _tambahNominal(n),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text('Kategori', style: tema.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final k in daftar)
                  ChoiceChip(
                    avatar: Icon(
                      ikonKategori[k.ikon] ?? Icons.category,
                      color: Color(k.warna),
                    ),
                    label: Text(k.nama),
                    selected: _kategoriId == k.id,
                    showCheckmark: false,
                    onSelected: (_) => setState(() {
                      _kategoriId = k.id;
                      _pesanError = null;
                    }),
                  ),
                ActionChip(
                  avatar: const Icon(Icons.add),
                  label: const Text('Baru'),
                  onPressed: _tambahKategori,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pilihTanggal,
                    icon: const Icon(Icons.calendar_today, size: 18),
                    label: Text(labelHari(_tanggal)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _catatan,
              textCapitalization: TextCapitalization.sentences,
              maxLength: 120,
              decoration: const InputDecoration(
                labelText: 'Catatan (boleh kosong)',
                counterText: '',
              ),
            ),
            if (_pesanError != null) ...[
              const SizedBox(height: 8),
              Text(
                _pesanError!,
                style: TextStyle(color: tema.colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _menyimpan ? null : _simpan,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Memberi peringatan kalau anggaran kategori ini hampir habis atau terlampaui.
Future<void> peringatkanAnggaran(
  ScaffoldMessengerState messenger,
  AnggaranRepository repo, {
  required int kategoriId,
  required DateTime bulan,
}) async {
  final status = await repo.statusKategori(kategoriId, bulan);
  if (status == null || status.level == LevelAnggaran.aman) return;
  final persen = (status.persen * 100).round();
  final pesan = status.level == LevelAnggaran.terlampaui
      ? 'Anggaran ${status.kategori.nama} terlampaui ($persen%)'
      : 'Anggaran ${status.kategori.nama} hampir habis ($persen%). Sisa ${rupiah(status.sisa)}';
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.orange),
            const SizedBox(width: 12),
            Expanded(child: Text(pesan)),
          ],
        ),
        duration: const Duration(seconds: 5),
      ),
    );
}

/// Pilihan tombol nominal cepat.
const nominalCepat = [5000, 10000, 20000, 50000, 100000];

/// 10000 -> "10rb", 1000000 -> "1jt"
String labelNominalCepat(int n) =>
    n >= 1000000 ? '${n ~/ 1000000}jt' : '${n ~/ 1000}rb';
