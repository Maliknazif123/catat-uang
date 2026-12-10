import 'package:material_ui/material_ui.dart';

import 'koko.dart';

/// Tampilan saat daftar masih kosong, ditemani Koko si Koin.
class Kosong extends StatelessWidget {
  const Kosong({
    super.key,
    required this.judul,
    this.keterangan,
    this.ekspresi = EkspresiKoko.biasa,
  });

  final String judul;
  final String? keterangan;
  final EkspresiKoko ekspresi;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Koko(ukuran: 96, ekspresi: ekspresi),
            const SizedBox(height: 16),
            Text(judul, style: tema.textTheme.titleMedium, textAlign: TextAlign.center),
            if (keterangan != null) ...[
              const SizedBox(height: 8),
              Text(
                keterangan!,
                style: tema.textTheme.bodyMedium?.copyWith(color: tema.colorScheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
