// Isi singkat kebijakan privasi (versi lengkap ada di halaman web,
// tautannya diisi di Play Console).

import 'package:material_ui/material_ui.dart';

class KebijakanPrivasiPage extends StatelessWidget {
  const KebijakanPrivasiPage({super.key});

  static const _bagian = [
    (
      'Data tersimpan di HP Anda',
      'Semua catatan, kategori, tagihan, anggaran, dan pengaturan disimpan hanya di HP ini. '
          'Tidak ada akun, login, atau server.',
    ),
    (
      'Tidak ada pengumpulan data',
      'Aplikasi tidak mengumpulkan nama, email, atau data keuangan Anda, tidak menampilkan iklan, '
          'dan tidak memakai analitik.',
    ),
    (
      'Latar ikut cuaca (opsional)',
      'Fitur ini mati sampai Anda menyalakannya. Jika dinyalakan, lokasi perkiraan HP (dibulatkan '
          'sekitar 1 km) dikirim ke layanan cuaca Open-Meteo paling sering sekali per jam, hanya untuk '
          'mengetahui cuaca saat ini. Lokasi tidak disimpan di aplikasi. Matikan kapan saja di menu Lainnya.',
    ),
    (
      'Izin yang dipakai',
      'Notifikasi untuk pengingat tagihan, izin berjalan setelah HP dinyalakan ulang '
          'untuk menjadwalkan ulang pengingat, serta lokasi perkiraan dan internet khusus '
          'untuk fitur latar ikut cuaca.',
    ),
    ('Ekspor dan backup', 'File CSV dan backup hanya dibuat saat Anda memintanya, di lokasi yang Anda pilih sendiri.'),
    (
      'Menghapus data',
      'Hapus catatan satu per satu di aplikasi, atau hapus semua data lewat '
          'Setelan HP → Aplikasi → Catat Uang → Penyimpanan → Hapus data.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Kebijakan privasi')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Card(
            color: tema.colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Icon(Icons.verified_user_outlined, color: tema.colorScheme.onPrimaryContainer, size: 32),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Data Anda tetap di HP Anda.',
                      style: tema.textTheme.titleMedium?.copyWith(color: tema.colorScheme.onPrimaryContainer),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          for (final (judul, isi) in _bagian) ...[
            const SizedBox(height: 16),
            Text(judul, style: tema.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(isi, style: tema.textTheme.bodyLarge),
          ],
          const SizedBox(height: 24),
          Text('Berlaku sejak 11 Desember 2026', style: tema.textTheme.bodySmall),
        ],
      ),
    );
  }
}
