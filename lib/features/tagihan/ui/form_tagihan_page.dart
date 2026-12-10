// Halaman tambah/ubah tagihan atau cicilan.

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../kategori/data/kategori_repository.dart';
import '../../pengaturan/data/pengaturan_repository.dart';
import '../../pengingat/data/pengingat_service.dart';
import '../data/tagihan_repository.dart';
import '../domain/jadwal.dart';

Future<void> bukaFormTagihan(BuildContext context, {TagihanData? awal}) {
  return Navigator.of(context).push(MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => FormTagihanPage(awal: awal),
  ));
}

class FormTagihanPage extends ConsumerStatefulWidget {
  const FormTagihanPage({super.key, this.awal});
  final TagihanData? awal;

  @override
  ConsumerState<FormTagihanPage> createState() => _FormTagihanPageState();
}

class _FormTagihanPageState extends ConsumerState<FormTagihanPage> {
  final _kunciForm = GlobalKey<FormState>();
  late final _nama = TextEditingController(text: widget.awal?.nama ?? '');
  late final _nominal =
      TextEditingController(text: widget.awal == null ? '' : angka(widget.awal!.nominal));
  late final _tenorTotal =
      TextEditingController(text: widget.awal?.tenorTotal?.toString() ?? '');
  late final _tenorDibayar =
      TextEditingController(text: (widget.awal?.tenorDibayar ?? 0).toString());
  late final _catatan = TextEditingController(text: widget.awal?.catatan ?? '');

  late bool _cicilan = widget.awal?.tenorTotal != null;
  late Perulangan _perulangan = widget.awal?.perulangan ?? Perulangan.bulanan;
  late DateTime _jatuhTempo = widget.awal?.jatuhTempo ?? _bawaanJatuhTempo();
  late int? _kategoriId = widget.awal?.kategoriId;

  bool get _modeUbah => widget.awal != null;

  static DateTime _bawaanJatuhTempo() {
    final s = DateTime.now();
    return DateTime(s.year, s.month, s.day);
  }

  @override
  void dispose() {
    for (final c in [_nama, _nominal, _tenorTotal, _tenorDibayar, _catatan]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Kategori bawaan: "Cicilan" untuk cicilan, "Tagihan" untuk tagihan.
  int? _kategoriBawaan(List<KategoriData> daftar) {
    final ikon = _cicilan ? 'cicilan' : 'tagihan';
    for (final k in daftar) {
      if (k.bawaan && k.ikon == ikon) return k.id;
    }
    return daftar.isEmpty ? null : daftar.first.id;
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _jatuhTempo,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Tanggal jatuh tempo',
    );
    if (hasil != null) setState(() => _jatuhTempo = hasil);
  }

  Future<void> _simpan(List<KategoriData> daftarKategori) async {
    if (!_kunciForm.currentState!.validate()) return;
    final kategoriId = _kategoriId ?? _kategoriBawaan(daftarKategori);
    if (kategoriId == null) return;

    final nominal = bacaNominal(_nominal.text)!;
    final tenorTotal = _cicilan ? int.parse(_tenorTotal.text) : null;
    final tenorDibayar = _cicilan ? int.parse(_tenorDibayar.text) : 0;
    final repo = ref.read(tagihanRepositoryProvider);
    final a = widget.awal;

    if (a == null) {
      await repo.tambah(TagihanCompanion.insert(
        nama: _nama.text.trim(),
        nominal: nominal,
        kategoriId: kategoriId,
        jatuhTempo: _jatuhTempo,
        hariAcuan: _jatuhTempo.day,
        perulangan: _perulangan,
        tenorTotal: Value(tenorTotal),
        tenorDibayar: Value(tenorDibayar),
        catatan: Value(_catatan.text.trim()),
      ));
      // Tagihan pertama: minta izin notifikasi supaya pengingat bisa muncul.
      if (ref.read(pengingatAktifProvider).value ?? true) {
        await ref.read(pengingatServiceProvider).mintaIzin();
      }
    } else {
      await repo.ubah(a.copyWith(
        nama: _nama.text.trim(),
        nominal: nominal,
        kategoriId: kategoriId,
        jatuhTempo: _jatuhTempo,
        hariAcuan: _jatuhTempo.day,
        perulangan: _perulangan,
        tenorTotal: Value(tenorTotal),
        tenorDibayar: tenorDibayar,
        catatan: _catatan.text.trim(),
        // Cicilan otomatis aktif lagi kalau tenornya ditambah.
        aktif: _cicilan ? tenorDibayar < tenorTotal! : a.aktif,
      ));
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _hapus() async {
    final a = widget.awal!;
    final yakin = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Hapus "${a.nama}"?'),
        content: const Text('Catatan pembayaran yang sudah tercatat tidak ikut terhapus.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (yakin != true || !mounted) return;
    await ref.read(tagihanRepositoryProvider).hapus(a.id);
    if (mounted) Navigator.of(context).pop();
  }

  String? _wajibAngka(String? v, {int minimal = 1}) {
    final n = int.tryParse(v ?? '');
    if (n == null) return 'Isi dengan angka';
    if (n < minimal) return 'Minimal $minimal';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final semua = ref.watch(semuaKategoriProvider).value ?? const <KategoriData>[];
    final daftarKategori = semua.where((k) => k.jenis == JenisTransaksi.pengeluaran).toList();
    final kategoriTerpilih = _kategoriId ?? _kategoriBawaan(daftarKategori);
    const jarak = SizedBox(height: 16);

    return Scaffold(
      appBar: AppBar(
        title: Text(_modeUbah ? 'Ubah tagihan' : 'Tagihan baru'),
        actions: [
          if (_modeUbah)
            IconButton(tooltip: 'Hapus', onPressed: _hapus, icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: Form(
        key: _kunciForm,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Tagihan'), icon: Icon(Icons.receipt_long)),
                ButtonSegment(value: true, label: Text('Cicilan'), icon: Icon(Icons.credit_card)),
              ],
              selected: {_cicilan},
              onSelectionChanged: (s) => setState(() {
                _cicilan = s.first;
                if (_cicilan && _perulangan == Perulangan.sekali) {
                  _perulangan = Perulangan.bulanan;
                }
              }),
            ),
            jarak,
            TextFormField(
              controller: _nama,
              textCapitalization: TextCapitalization.sentences,
              maxLength: 60,
              decoration: InputDecoration(
                labelText: 'Nama',
                hintText: _cicilan ? 'Contoh: Cicilan motor' : 'Contoh: Listrik PLN',
              ),
              validator: (v) => (v ?? '').trim().isEmpty ? 'Nama wajib diisi' : null,
            ),
            const SizedBox(height: 4),
            TextFormField(
              controller: _nominal,
              keyboardType: TextInputType.number,
              inputFormatters: [PemisahRibuanFormatter()],
              decoration: const InputDecoration(labelText: 'Nominal', prefixText: 'Rp '),
              validator: (v) => (bacaNominal(v ?? '') ?? 0) <= 0 ? 'Nominal wajib diisi' : null,
            ),
            jarak,
            DropdownButtonFormField<int>(
              initialValue: kategoriTerpilih,
              decoration: const InputDecoration(labelText: 'Kategori'),
              items: [
                for (final k in daftarKategori) DropdownMenuItem(value: k.id, child: Text(k.nama)),
              ],
              onChanged: (v) => setState(() => _kategoriId = v),
            ),
            jarak,
            OutlinedButton.icon(
              onPressed: _pilihTanggal,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                alignment: Alignment.centerLeft,
              ),
              icon: const Icon(Icons.event),
              label: Text('Jatuh tempo: ${tanggalPanjang(_jatuhTempo)}'),
            ),
            jarak,
            Text('Berulang', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<Perulangan>(
              segments: [
                for (final p in Perulangan.values)
                  if (!_cicilan || p != Perulangan.sekali)
                    ButtonSegment(value: p, label: Text(labelPerulangan(p))),
              ],
              selected: {_perulangan},
              onSelectionChanged: (s) => setState(() => _perulangan = s.first),
            ),
            if (_cicilan) ...[
              jarak,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _tenorDibayar,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(labelText: 'Sudah dibayar', suffixText: 'kali'),
                      validator: (v) {
                        final e = _wajibAngka(v, minimal: 0);
                        if (e != null) return e;
                        final total = int.tryParse(_tenorTotal.text);
                        if (total != null && int.parse(v!) > total) {
                          return 'Tidak boleh lebih dari tenor';
                        }
                        return null;
                      },
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(12, 16, 12, 0),
                    child: Text('dari'),
                  ),
                  Expanded(
                    child: TextFormField(
                      controller: _tenorTotal,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(labelText: 'Tenor', suffixText: 'kali'),
                      validator: (v) => _wajibAngka(v),
                    ),
                  ),
                ],
              ),
            ],
            jarak,
            TextFormField(
              controller: _catatan,
              maxLength: 120,
              decoration: const InputDecoration(labelText: 'Catatan (boleh kosong)'),
            ),
            jarak,
            FilledButton(
              onPressed: () => _simpan(daftarKategori),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
