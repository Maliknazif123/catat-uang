import 'package:material_ui/material_ui.dart';

/// Tampilan saat daftar masih kosong.
class Kosong extends StatelessWidget {
  const Kosong({super.key, required this.ikon, required this.judul, this.keterangan});

  final IconData ikon;
  final String judul;
  final String? keterangan;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: 64, color: tema.colorScheme.outline),
            const SizedBox(height: 16),
            Text(judul, style: tema.textTheme.titleMedium, textAlign: TextAlign.center),
            if (keterangan != null) ...[
              const SizedBox(height: 8),
              Text(
                keterangan!,
                style: tema.textTheme.bodyMedium
                    ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
