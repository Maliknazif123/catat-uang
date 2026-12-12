// Halaman "Beranda": header berwarna dengan Koko & saldo, lalu ringkasan,
// peringatan anggaran, grafik, dan tagihan terdekat.

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/rupiah.dart';
import '../../../core/providers.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/koko.dart';
import '../../anggaran/data/anggaran_repository.dart';
import '../../anggaran/ui/anggaran_page.dart';
import '../../cuaca/data/cuaca_repository.dart';
import '../../demo/data_contoh.dart';
import '../../pengaturan/data/pengaturan_repository.dart';
import '../../tagihan/data/tagihan_repository.dart';
import '../../tagihan/ui/tagihan_page.dart';
import '../../transaksi/data/transaksi_repository.dart';
import '../../transaksi/ui/form_transaksi_sheet.dart';
import '../domain/pesan_koko.dart';
import '../domain/statistik.dart';
import 'grafik.dart';
import 'kartu_ringkasan_bulan.dart';
import 'langit.dart';
import 'rekap_page.dart';

class BerandaPage extends ConsumerWidget {
  const BerandaPage({super.key, this.keTagihan, this.keAnggaran});

  final VoidCallback? keTagihan;
  final VoidCallback? keAnggaran;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sekarang = ref.watch(jamProvider)();
    final bulan = bulanIni();
    final transaksi = ref.watch(transaksiBulanProvider(bulan)).value ?? const [];
    final tagihan = ref.watch(tagihanAktifProvider).value ?? const [];
    final peringatan = ref.watch(statusAnggaranProvider).where((s) => s.level != LevelAnggaran.aman).toList();
    // Pengguna baru: belum ada catatan sama sekali (bukan sekadar bulan ini).
    final tercatat = ref.watch(tanggalTercatatProvider);
    final penggunaBaru = tercatat.hasValue && tercatat.value!.isEmpty && transaksi.isEmpty;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Ikon status bar putih di atas header berwarna.
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            HeaderBeranda(bulan: bulan, sekarang: sekarang),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  KartuRingkasanBulan(sekarang: sekarang),
                  if (peringatan.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _Judul('Perhatikan anggaran', aksi: 'Lihat', onAksi: keAnggaran),
                    for (final s in peringatan.take(2)) ...[
                      KartuAnggaran(status: s, onTap: keAnggaran),
                      const SizedBox(height: 10),
                    ],
                  ],
                  if (penggunaBaru) ...[const SizedBox(height: 20), const KartuMulai()],
                  // Grafik baru ditampilkan setelah ada catatan pertama.
                  if (!penggunaBaru) ...[
                    const SizedBox(height: 20),
                    _Judul(
                      'Ke mana uangmu pergi?',
                      aksi: 'Rekap',
                      onAksi: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RekapPage())),
                    ),
                    GrafikKategori(transaksi: transaksi),
                    const SizedBox(height: 20),
                    const _Judul('Pengeluaran per minggu'),
                    GrafikMingguan(transaksi: transaksi, bulan: bulan),
                  ],
                  const SizedBox(height: 20),
                  _Judul('Tagihan terdekat', aksi: tagihan.isEmpty ? null : 'Lihat semua', onAksi: keTagihan),
                  if (tagihan.isEmpty)
                    const Card(
                      child: ListTile(
                        leading: Koko(ukuran: 36, ekspresi: EkspresiKoko.senang),
                        title: Text('Tidak ada tagihan, santai dulu~'),
                      ),
                    )
                  else
                    for (final t in tagihan.take(3)) ...[KartuTagihan(tagihan: t), const SizedBox(height: 10)],
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          heroTag: null,
          tooltip: 'Tambah catatan',
          onPressed: () => bukaFormTransaksi(context),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Catat'),
        ),
      ),
    );
  }
}

class _Judul extends StatelessWidget {
  const _Judul(this.teks, {this.aksi, this.onAksi});
  final String teks;
  final String? aksi;
  final VoidCallback? onAksi;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 36),
        child: Row(
          children: [
            Expanded(child: Text(teks, style: Theme.of(context).textTheme.titleMedium)),
            if (aksi != null) TextButton(onPressed: onAksi, child: Text(aksi!)),
          ],
        ),
      ),
    );
  }
}

/// Header berwarna penuh: Koko, sapaan, hari beruntun, dan saldo bulan ini.
class HeaderBeranda extends ConsumerWidget {
  const HeaderBeranda({super.key, required this.bulan, required this.sekarang});
  final DateTime bulan;
  final DateTime sekarang;

  static String sapaan(DateTime s) {
    return switch (waktuHari(s)) {
      WaktuHari.pagi => 'Selamat pagi!',
      WaktuHari.siang => 'Selamat siang!',
      WaktuHari.sore => 'Selamat sore!',
      WaktuHari.malam => 'Selamat malam!',
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transaksi = ref.watch(transaksiBulanProvider(bulan)).value ?? const [];
    final bulanLalu = ref.watch(transaksiBulanProvider(DateTime(bulan.year, bulan.month - 1))).value;
    final tanggal = ref.watch(tanggalTercatatProvider).value ?? const [];
    final sembunyi = ref.watch(sembunyikanSaldoProvider).value ?? false;
    final ringkasan = hitungRingkasan(transaksi);
    final beruntun = hariBeruntun(tanggal, sekarang);
    final cuacaAktif = ref.watch(latarCuacaAktifProvider).value ?? false;
    final cuacaDiketahui = cuacaAktif ? ref.watch(cuacaProvider).value : null;
    final pesan = tentukanPesanKoko(
      anggaran: ref.watch(statusAnggaranProvider),
      tagihanAktif: ref.watch(tagihanAktifProvider).value ?? const [],
      sudahMencatatHariIni: tanggal.any((t) => hariSaja(t) == hariSaja(sekarang)),
      sekarang: sekarang,
      cuaca: cuacaDiketahui,
      penggunaBaru: ref.watch(tanggalTercatatProvider).value?.isEmpty ?? false,
    );
    final perubahan = bulanLalu == null
        ? null
        : perubahanPeriodeSama(bulanIni: transaksi, bulanLalu: bulanLalu, sekarang: sekarang);

    final tema = Theme.of(context);
    const putih = Colors.white;
    String tampil(int n) => sembunyi ? 'Rp •••••••' : rupiah(n);
    final atas = MediaQuery.paddingOf(context).top;

    final waktu = waktuHari(sekarang);
    final cuaca = ref.watch(cuacaProvider).value ?? Cuaca.cerah;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 600),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: gradasiWaktu(context.gaya.gradasi, waktu, cuaca),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 600),
              layoutBuilder: (sekarang, sebelumnya) =>
                  Stack(fit: StackFit.expand, children: [...sebelumnya, ?sekarang]),
              child: LatarLangit(
                key: ValueKey((waktu, cuaca)),
                waktu: waktu,
                cuaca: cuaca,
                animasi: ref.watch(animasiLatarProvider),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, atas + 12, 12, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(color: putih.withValues(alpha: 0.22), shape: BoxShape.circle),
                      child: Koko(ukuran: 48, ekspresi: pesan.ekspresi, aksesori: pesan.aksesori),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sapaan(sekarang),
                            style: tema.textTheme.titleLarge?.copyWith(color: putih, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            pesan.teks,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: tema.textTheme.bodyMedium?.copyWith(color: putih.withValues(alpha: 0.92)),
                          ),
                        ],
                      ),
                    ),
                    if (beruntun >= 2)
                      Tooltip(
                        message: '$beruntun hari berturut-turut mencatat',
                        child: Container(
                          margin: const EdgeInsets.only(left: 8, right: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: putih.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '🔥 $beruntun',
                            style: tema.textTheme.labelLarge?.copyWith(color: putih, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Sisa uang ${bulanTahun(bulan)}',
                        style: tema.textTheme.labelLarge?.copyWith(color: putih.withValues(alpha: 0.9)),
                      ),
                    ),
                    IconButton(
                      tooltip: sembunyi ? 'Tampilkan nominal' : 'Sembunyikan nominal',
                      color: putih,
                      visualDensity: VisualDensity.compact,
                      icon: Icon(sembunyi ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                      onPressed: () => ref
                          .read(pengaturanRepositoryProvider)
                          .simpan(PengaturanRepository.kunciSembunyikanSaldo, '${!sembunyi}'),
                    ),
                  ],
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    tampil(ringkasan.saldo),
                    style: tema.textTheme.displaySmall?.copyWith(color: putih, fontWeight: FontWeight.w700),
                  ),
                ),
                if (perubahan != null && perubahan != 0 && transaksi.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: putih.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      perubahan < 0
                          ? '👏 ${-perubahan}% lebih hemat dari bulan lalu'
                          : '👀 $perubahan% lebih boros dari bulan lalu',
                      style: tema.textTheme.labelMedium?.copyWith(color: putih, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Row(
                    children: [
                      _Pil(ikon: Icons.south_west_rounded, label: 'Masuk', nilai: tampil(ringkasan.pemasukan)),
                      const SizedBox(width: 10),
                      _Pil(ikon: Icons.north_east_rounded, label: 'Keluar', nilai: tampil(ringkasan.pengeluaran)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Pil extends StatelessWidget {
  const _Pil({required this.ikon, required this.label, required this.nilai});
  final IconData ikon;
  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    const putih = Colors.white;
    final tema = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: putih.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: putih.withValues(alpha: 0.25), shape: BoxShape.circle),
              child: Icon(ikon, color: putih, size: 16),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: tema.textTheme.labelSmall?.copyWith(color: putih.withValues(alpha: 0.85))),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      nilai,
                      style: tema.textTheme.titleSmall?.copyWith(color: putih, fontWeight: FontWeight.w700),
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

/// Ajakan untuk pengguna yang belum pernah mencatat.
class KartuMulai extends StatelessWidget {
  const KartuMulai({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: Column(
          children: [
            const Koko(ukuran: 88),
            const SizedBox(height: 14),
            Text(
              'Yuk catat pengeluaran pertamamu!',
              textAlign: TextAlign.center,
              style: tema.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              'Cukup 3 ketukan: isi nominal, pilih kategori, simpan. Grafik dan rekap akan muncul di sini.',
              textAlign: TextAlign.center,
              style: tema.textTheme.bodyMedium?.copyWith(color: tema.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => bukaFormTransaksi(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Catat sekarang'),
            ),
            // Versi demo di browser: isi data contoh supaya langsung terlihat ramai.
            if (kIsWeb)
              Consumer(
                builder: (context, ref, _) => TextButton(
                  onPressed: () => isiDataContoh(ref.read(databaseProvider)),
                  child: const Text('Coba dengan data contoh'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
